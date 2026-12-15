#!/usr/bin/env bash
# The tarball of a release and the AUR package of the PKGBUILD beside this
# script, built and pushed by the workflow. Runs as root in its container, in
# the checkout.
#
#   .github/release.sh build <version>
#   .github/release.sh push     with AUR_SSH_KEY
set -euo pipefail

name=d2launcher
out=target/package
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# target/d2launcher-<version>.tar.gz: src/ with the version stamped and read
# back, and the license. Owner and times come from no one's machine, so a rerun
# writes the same bytes. Then the PKGBUILD stamped for it, its .SRCINFO, and the
# package. makepkg refuses root. Read back: the package holds the files of the
# tarball.
build() {
    local version="$1" tarball sum file
    local dist="${work}/dist/${name}-${version}"
    tarball="target/${name}-${version}.tar.gz"
    mkdir -p "$dist" "$out"
    cp -R src/. LICENSE "$dist"
    sed -i "s/^VERSION='{{VERSION}}'\$/VERSION='${version}'/" "${dist}/d2launcher"
    [[ "$("${dist}/d2launcher" --version)" == "$version" ]]
    tar --sort=name --mtime="@$(git -c safe.directory="$PWD" log -1 --format=%ct)" \
        --owner=0 --group=0 --numeric-owner -C "${dist%/*}" -cf - "${name}-${version}" |
        gzip -9n >"$tarball"

    sum="$(sha256sum "$tarball")"
    cp "$tarball" "$out"
    sed -e "s/{{VERSION}}/${version}/" -e "s/{{SHA256}}/${sum%% *}/" .github/PKGBUILD >"${out}/PKGBUILD"
    id builder >/dev/null 2>&1 || useradd --create-home builder
    chown -R builder "$out"
    runuser -u builder -- makepkg --dir "$out" --printsrcinfo >"${work}/.SRCINFO"
    cp "${work}/.SRCINFO" "$out"
    runuser -u builder -- makepkg --dir "$out" --nodeps --noconfirm
    bsdtar -xf "$out"/*.pkg.tar.zst -C "$work"
    tar -xzf "$tarball" -C "$work"
    for file in d2launcher d2launcher.svg tweaks; do
        diff -r "${work}/usr/share/${name}/${file}" "${work}/${name}-${version}/${file}"
    done
}

# The built package in place of what the AUR has. The host key is the one whose
# fingerprint https://aur.archlinux.org names.
push() {
    local version
    out="$(realpath "$out")"
    version="$(sed -n 's/^\tpkgver = //p' "${out}/.SRCINFO")"
    (umask 077 && printf '%s\n' "$AUR_SSH_KEY" >"${work}/key")
    echo 'aur.archlinux.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEuBKrPzbawxA/k2g6NcyV5jmqwJ2s+zpgZGZ7tpLIcN' >"${work}/known_hosts"
    export GIT_SSH_COMMAND="ssh -i ${work}/key -o IdentitiesOnly=yes -o UserKnownHostsFile=${work}/known_hosts -o StrictHostKeyChecking=yes"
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
    git -c user.name=murkl -c user.email=murkl@users.noreply.github.com commit --quiet -m "$version"
    git push --quiet origin HEAD:master
}

"$@"
