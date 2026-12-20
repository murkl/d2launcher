#!/usr/bin/env bash

# @name cnc-ddraw
# @description Draws the game with DirectDraw, for older graphics cards.
# @game all
# @conflicts d2gl
# @options -ddraw
# @settings cnc-ddraw config.exe
# @env CNC_DDRAW_VERSION=v7.1.0.0
# @download cnc-ddraw.zip 0b13ab89a64c9918189b1dadd449ef6ed3cb3b7b19cabd96d8adbd95505bb908 https://github.com/FunkyFr3sh/cnc-ddraw/releases/download/$CNC_DDRAW_VERSION/cnc-ddraw.zip

set -euo pipefail

# A reinstall keeps the settings. New ones start borderless: exclusive fullscreen
# minimizes when another window takes the focus, and the picture can stay black.
# Alt+Enter changes between this and a window. The picture keeps its aspect ratio.
ini="${D2_DIR}/ddraw.ini"
if [[ ! -f $ini ]]; then
    unzip -p cnc-ddraw.zip ddraw.ini |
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
unzip -qo cnc-ddraw.zip -x ddraw.ini -d "$D2_DIR"
[[ ! -f ${ini}.part ]] || mv "${ini}.part" "$ini"
echo 'Settings: Tweaks › cnc-ddraw › Settings'
