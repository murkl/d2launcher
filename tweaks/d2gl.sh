#!/usr/bin/env bash
# Installs the newest D2GL, GavinK88's for Median XL or bayaraa's for Diablo II.
set -euo pipefail

fetch() {
    curl --proto '=https' --proto-redir '=https' -fsSL "$@"
}

if [[ -f ${D2_DIR}/D2Sigma.dll ]]; then
    zip="${D2_CACHE}/d2gl-gavink88.zip"
    url=https://github.com/GavinK88/d2gl-mxl-1.0/releases/latest/download/Release.zip
else
    zip="${D2_CACHE}/d2gl-bayaraa.zip"
    # bayaraa names each zip after its version.
    url="$(fetch https://api.github.com/repos/bayaraa/d2gl/releases/latest |
        jq -er 'first(.assets[] | select(.name | endswith(".zip")) | .browser_download_url)')" || url=''
fi
# Offline, the last download installs again, so Diablo II alone starts without a server.
if [[ -n $url ]] && fetch -o "${zip}.part" "$url"; then
    mv -f "${zip}.part" "$zip"
elif [[ -f $zip ]]; then
    echo 'D2GL download failed, the last download is installed.'
else
    echo 'D2GL download failed.' >&2
    exit 1
fi
list="$(unzip -Z1 "$zip")"
# unzip -x warns when no entry matches, as in GavinK88's zip.
mapfile -t files < <(grep -v '\.md$' <<<"$list")
unzip -qo "$zip" "${files[@]}" -d "$D2_DIR"
echo 'D2GL runs with the launch option -3dfx, the default. Ctrl+O opens its settings in the game.'
