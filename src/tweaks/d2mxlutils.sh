#!/usr/bin/env bash
# @name D2MXLUtils
# @description Notifies of item drops.
# @game median-xl
# @launch d2mxlutils/d2mxlutils.sh %command%
# @conflicts none
# @settings none
set -euo pipefail

# D2MXLUtils reads the game through ptrace, which Yama limits to parents.
ptrace_allowed() {
    [[ "$(cat /proc/sys/kernel/yama/ptrace_scope 2>/dev/null || echo 0)" == 0 ]]
}

# With arguments, as the launch options call the copy in the game folder, it
# starts D2MXLUtils once and then the game, the game alone where ptrace is limited.
if (($#)); then
    here="$(dirname "$(readlink -f "$0")")"
    if ! ptrace_allowed; then
        echo 'D2MXLUtils not started. It requires kernel.yama.ptrace_scope=0.' >&2
        exec "$@"
    fi
    # Run in place, without FUSE, the AppImage stays where its updater replaces it.
    flock -n "${here}/d2mxlutils.lock" "${here}/d2mxlutils.AppImage" --appimage-extract-and-run \
        </dev/null >"${here}/d2mxlutils.log" 2>&1 &
    exec "$@"
fi

if ! ptrace_allowed; then
    echo 'kernel.yama.ptrace_scope=0 required.' >&2
    echo 'Run: sudo sysctl kernel.yama.ptrace_scope=0' >&2
    exit 1
fi

fetch() {
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL --connect-timeout 10 \
        --speed-limit 1024 --speed-time 60 "$@"
}

# The tested release with the sha256 of its AppImage. D2MXLUTILS_VERSION names
# another, checked against the sha256 its release lists.
# v1.27.8 starts but cannot read the game under Wine. Raise it to a release with
# https://github.com/synonymouse/D2MXLUtils/pull/20.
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
install -m 755 "$0" "${dir}.part/d2mxlutils.sh"
rm -rf "$dir"
mv "${dir}.part" "$dir"
echo 'Requires kernel.yama.ptrace_scope=0, also after a reboot.'
