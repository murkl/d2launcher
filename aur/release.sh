#!/usr/bin/env bash
# The AUR package of a version tag out of aur/PKGBUILD, built and pushed. The
# same file in every project released this way. Runs locally as in any pipeline.
#
#   aur/release.sh package <version>   dist/aur/: PKGBUILD, .SRCINFO, package, root/
#   aur/release.sh publish             with access to the AUR or AUR_SSH_KEY
set -euo pipefail

cd "$(dirname "$0")/.."
out="${PWD}/dist/aur"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# makepkg refuses root, which a pipeline's container often is. There it runs as
# builder, on a copy that holds nothing publish pushes. builder owns the whole work
# folder, which mktemp makes for root alone.
as_builder() {
    if [ "$(id -u)" -ne 0 ]; then
        "$@"
        return
    fi
    id builder >/dev/null 2>&1 || useradd --create-home builder
    chown -R builder "$work"
    runuser -u builder -- env HOME=/home/builder "$@"
}

# A field of the built .SRCINFO.
field() {
    sed -n "s/^\s*$1 = //p" "${out}/.SRCINFO"
}

# aur/PKGBUILD stamped for the tag's source tarball, its .SRCINFO, and the
# package, unpacked to root/ for the read-back of the Makefile.
package() {
    local version="${1:?aur: package needs a version}" src file sum
    local -a needed
    rm -rf "$out"
    mkdir -p "$out" "${work}/build"
    sed "s/{{VERSION}}/${version}/" aur/PKGBUILD >"${work}/build/PKGBUILD"
    as_builder makepkg --dir "${work}/build" --printsrcinfo >"${out}/.SRCINFO"
    src="$(field source)"
    if [[ "$src" != *::https://* || "$src" == *$'\n'* ]]; then
        echo "aur: aur/PKGBUILD needs one source as name::https://..." >&2
        exit 1
    fi
    file="${work}/build/${src%%::*}"
    curl --proto '=https' --proto-redir '=https' -fsSL -o "$file" "${src#*::}"
    sum="$(sha256sum "$file")"
    sed -i "s/{{SHA256}}/${sum%% *}/" "${work}/build/PKGBUILD"
    as_builder makepkg --dir "${work}/build" --printsrcinfo >"${out}/.SRCINFO"
    cp "${work}/build/PKGBUILD" "$out"
    # A container has the build tools only once they are installed.
    if [ "$(id -u)" -eq 0 ]; then
        mapfile -t needed < <(field makedepends)
        [ "${#needed[@]}" -eq 0 ] || pacman -S --needed --noconfirm -- "${needed[@]}"
    fi
    # PKGDEST and PKGEXT override a local makepkg.conf.
    as_builder env PKGDEST="${work}/build" PKGEXT=.pkg.tar.zst makepkg --dir "${work}/build" --nodeps --noconfirm
    cp "${work}/build"/*.pkg.tar.zst "$out"
    mkdir "${out}/root"
    # As root, bsdtar would keep a setuid bit the build has set.
    bsdtar --no-same-owner --no-same-permissions -xf "$out"/*.pkg.tar.zst -C "${out}/root"
}

# The built package in place of what the AUR has, committed as its maintainer.
# The host key is the one whose fingerprint https://aur.archlinux.org names.
publish() {
    local name version maintainer author email ssh
    name="$(field pkgbase)"
    version="$(field pkgver)"
    maintainer="$(sed -n 's/^# Maintainer: //p' "${out}/PKGBUILD")"
    if ! [[ "$maintainer" =~ ^(.+)\ \<(.+)\>$ ]]; then
        echo "aur: aur/PKGBUILD has no '# Maintainer: name <email>'" >&2
        exit 1
    fi
    author="${BASH_REMATCH[1]}"
    email="${BASH_REMATCH[2]}"
    echo 'aur.archlinux.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEuBKrPzbawxA/k2g6NcyV5jmqwJ2s+zpgZGZ7tpLIcN' >"${work}/known_hosts"
    ssh="ssh -o UserKnownHostsFile=${work}/known_hosts -o StrictHostKeyChecking=yes"
    if [ -n "${AUR_SSH_KEY:-}" ]; then
        (umask 077 && printf '%s\n' "$AUR_SSH_KEY" >"${work}/key")
        ssh+=" -i ${work}/key -o IdentitiesOnly=yes"
    fi
    export GIT_SSH_COMMAND="$ssh"
    git clone --quiet "ssh://aur@aur.archlinux.org/${name}.git" "${work}/repo"
    cd "${work}/repo"
    # What is there goes first, so a file the release no longer has goes with it.
    git rm -q -r --ignore-unmatch -- .
    cp "${out}/PKGBUILD" "${out}/.SRCINFO" .
    git add -A
    if git diff --cached --quiet; then
        echo "aur: ${name} ${version} is there already"
        return
    fi
    git -c user.name="$author" -c user.email="$email" commit --quiet -m "$version"
    git push --quiet origin HEAD:master
}

"$@"
