#!/usr/bin/env bash
# Installs the newest D2GL of bayaraa for Diablo II alone.
set -euo pipefail

fetch() {
    curl --proto '=https' --proto-redir '=https' -fsSL "$@"
}

# Median XL brings its own D2GL, which an update would list as changed.
if [[ -f ${D2_DIR}/D2Sigma.dll ]]; then
    echo 'Median XL brings D2GL.' >&2
    exit 1
fi
zip="${D2_CACHE}/d2gl-bayaraa.zip"
# bayaraa names each zip after its version.
url="$(fetch https://api.github.com/repos/bayaraa/d2gl/releases/latest |
    jq -er 'first(.assets[] | select(.name | endswith(".zip")) | .browser_download_url)')" || url=''
# Offline, the last download installs again, so Diablo II alone starts without a server.
if [[ -n $url ]] && fetch -o "${zip}.part" "$url"; then
    mv -f "${zip}.part" "$zip"
elif [[ -f $zip ]]; then
    echo 'D2GL download failed, the last download is installed.'
else
    echo 'D2GL download failed.' >&2
    exit 1
fi
unzip -qo "$zip" -x '*.md' -d "$D2_DIR"
echo 'Starts with the launch option -3dfx, the default.'
echo 'Ctrl+O opens its settings in the game.'
