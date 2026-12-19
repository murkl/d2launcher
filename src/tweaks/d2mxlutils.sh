#!/usr/bin/env bash
# @name D2MXLUtils
# @description Notifies of item drops.
# @game median-xl
# @wrapper d2mxlutils/d2mxlutils.sh
# @conflicts d2stats
set -euo pipefail

# D2Stats hangs beside D2MXLUtils, which drops signals Wine sends to the game, and
# both write their code to the same place in it. Remove @conflicts with a release of
# https://github.com/synonymouse/D2MXLUtils/pull/24 and pull/25.

# D2MXLUtils reads the game through ptrace, which Yama limits to parents.
ptrace_allowed() {
    [[ "$(cat /proc/sys/kernel/yama/ptrace_scope 2>/dev/null || echo 0)" == 0 ]]
}

# Whether the permission outlasts a reboot, by the files as systemd applies them.
ptrace_permanent() {
    local value
    [[ -e /proc/sys/kernel/yama/ptrace_scope ]] || return 0
    value="$(systemd-analyze cat-config sysctl.d 2>/dev/null |
        sed -nE 's|^[[:space:]]*-?kernel[./]yama[./]ptrace_scope[[:space:]]*=[[:space:]]*([0-9]+).*|\1|p' |
        tail -n 1)"
    [[ $value == 0 ]]
}

# With arguments, as @wrapper calls the copy in the game folder, it
# starts D2MXLUtils once and then the game, the game alone where ptrace is limited.
if (($#)); then
    here="$(dirname "$(readlink -f "$0")")"
    if ! ptrace_allowed; then
        echo 'D2MXLUtils not started. It requires kernel.yama.ptrace_scope=0.' >&2
        exec "$@"
    fi
    # Run in place, without FUSE, the AppImage stays where its updater replaces it.
    BASH_ENV="${here}/apprun.sh" APPIMAGE_EXTRACT_AND_RUN=1 \
        flock -n "${here}/d2mxlutils.lock" "${here}/d2mxlutils.AppImage" \
        </dev/null >"${here}/d2mxlutils.log" 2>&1 &
    # D2MXLUtils takes addresses above 2 GiB for errors, so the game gets lower ones.
    # Remove with a release of https://github.com/synonymouse/D2MXLUtils/pull/20.
    exec setarch --addr-compat-layout "$@"
fi

if ! ptrace_allowed; then
    echo '! Memory access required: Allow D2MXLUtils to read the game until the next reboot:'
    echo '    sudo sysctl kernel.yama.ptrace_scope=0'
    exit 1
fi

fetch() {
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL --connect-timeout 10 \
        --speed-limit 1024 --speed-time 60 "$@"
}

# The tested release with the sha256 of its AppImage. D2MXLUTILS_VERSION names
# another, checked against the sha256 its release lists.
tested=v1.27.8
version="${D2MXLUTILS_VERSION:-$tested}"
if [[ ! $version =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo 'D2MXLUTILS_VERSION is a release, such as v1.27.8.' >&2
    exit 1
fi
image="${D2_CACHE}/d2mxlutils-${version}.AppImage"
if [[ ! -f $image ]]; then
    if [[ $version == "$tested" ]]; then
        sum=7805047c47e053ba39c29706e1708ddd136cd398f284ea3f79eb6f975a4de99f
    else
        sum="$(fetch "https://api.github.com/repos/synonymouse/D2MXLUtils/releases/tags/${version}" |
            jq -er '.assets[] | select(.name == "d2mxlutils.AppImage") | .digest | ltrimstr("sha256:")')"
    fi
    fetch -o "${image}.part" "https://github.com/synonymouse/D2MXLUtils/releases/download/${version}/d2mxlutils.AppImage"
    echo "${sum}  ${image}.part" | sha256sum -c --quiet
    mv -f "${image}.part" "$image"
fi
dir="${D2_DIR}/d2mxlutils"
rm -rf "${dir}.part"
mkdir -p "${dir}.part"
install -m 755 "$image" "${dir}.part/d2mxlutils.AppImage"
# bash reads this before AppRun, the script that starts the unpacked AppImage, after
# an update of D2MXLUtils too. The program gets the name Proton gives the windows of
# the game, so the desktop shows them all as one app.
cat >"${dir}.part/apprun.sh" <<'EOF'
if [[ ${0##*/} == AppRun ]]; then
    ln -sf d2mxlutils "${0%/*}/usr/bin/steam_app_${SteamAppId}"
    sed -i --follow-symlinks "s/^Exec=d2mxlutils$/Exec=steam_app_${SteamAppId}/" "${0%/*}"/*.desktop
fi
EOF
install -m 755 "$0" "${dir}.part/d2mxlutils.sh"
rm -rf "$dir"
mv "${dir}.part" "$dir"
if ! ptrace_permanent; then
    echo '! Required after each reboot: Allow D2MXLUtils to read the game:'
    echo '    sudo sysctl kernel.yama.ptrace_scope=0'
    echo 'Or permanently: Any program of the user can then always read the memory of the others.'
    echo "    echo 'kernel.yama.ptrace_scope=0' | sudo tee /etc/sysctl.d/99-d2mxlutils.conf"
fi
