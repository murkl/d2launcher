#!/usr/bin/env bash
# Installs the newest cnc-ddraw with its settings program.
set -euo pipefail

zip="${D2_CACHE}/cnc-ddraw.zip"
curl --proto '=https' --proto-redir '=https' -fsSL -o "${zip}.part" \
    https://github.com/FunkyFr3sh/cnc-ddraw/releases/latest/download/cnc-ddraw.zip
mv -f "${zip}.part" "$zip"
unzip -qo "$zip" -d "$D2_DIR"
echo 'Starts with the launch option -ddraw.'
echo 'Settings › cnc-ddraw Settings changes it.'
