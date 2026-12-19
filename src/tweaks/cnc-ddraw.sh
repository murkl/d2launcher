#!/usr/bin/env bash
# @name cnc-ddraw
# @description Draws the game with DirectDraw, for older graphics cards.
# @game all
# @wrapper none
# @options -ddraw
# @conflicts d2gl
# @settings cnc-ddraw config.exe
set -euo pipefail

fetch() {
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL --connect-timeout 10 \
        --speed-limit 1024 --speed-time 60 "$@"
}

# The tested release with the sha256 of its zip. CNC_DDRAW_VERSION names another,
# checked against the sha256 its release lists. Releases before mid-2025 list none.
tested=v7.1.0.0
version="${CNC_DDRAW_VERSION:-$tested}"
if [[ ! $version =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo 'CNC_DDRAW_VERSION is a release, such as v7.1.0.0.' >&2
    exit 1
fi
zip="${D2_CACHE}/cnc-ddraw-${version}.zip"
if [[ ! -f $zip ]]; then
    if [[ $version == "$tested" ]]; then
        sum=0b13ab89a64c9918189b1dadd449ef6ed3cb3b7b19cabd96d8adbd95505bb908
    else
        sum="$(fetch "https://api.github.com/repos/FunkyFr3sh/cnc-ddraw/releases/tags/${version}" |
            jq -r '.assets[] | select(.name == "cnc-ddraw.zip") | .digest // "" | ltrimstr("sha256:")')"
    fi
    fetch -o "${zip}.part" "https://github.com/FunkyFr3sh/cnc-ddraw/releases/download/${version}/cnc-ddraw.zip"
    [[ -z $sum ]] || echo "${sum}  ${zip}.part" | sha256sum -c --quiet
    mv -f "${zip}.part" "$zip"
fi
# A reinstall keeps the settings. New ones start borderless: exclusive fullscreen
# minimizes when another window takes the focus, and the picture can stay black.
# Alt+Enter changes between this and a window. The picture keeps its aspect ratio.
ini="${D2_DIR}/ddraw.ini"
if [[ ! -f $ini ]]; then
    unzip -p "$zip" ddraw.ini |
        sed -e '0,/^fullscreen=false/s//fullscreen=true/' -e '0,/^windowed=false/s//windowed=true/' \
            -e '0,/^toggle_upscaled=false/s//toggle_upscaled=true/' \
            -e '0,/^maintas=false/s//maintas=true/' >"${ini}.part"
    if ! grep -q '^fullscreen=true' "${ini}.part" || ! grep -q '^windowed=true' "${ini}.part" ||
        ! grep -q '^toggle_upscaled=true' "${ini}.part" || ! grep -q '^maintas=true' "${ini}.part"; then
        rm "${ini}.part"
        echo 'Display settings of cnc-ddraw not found.' >&2
        exit 1
    fi
fi
unzip -qo "$zip" -x ddraw.ini -d "$D2_DIR"
[[ ! -f ${ini}.part ]] || mv "${ini}.part" "$ini"
echo 'Settings: Tweaks › cnc-ddraw › Settings'
