#!/usr/bin/env bash

# @name D2GL
# @description Draws the game with OpenGL and adds shaders.
# @game diablo2
# @conflicts cnc-ddraw
# @provides glide3x.dll
# @options -3dfx
# @env D2GL_VERSION=v1.3.3
# @download d2gl.zip 33862ab74f314f9e72f992dd8850f8bfd0d6533ef0e4a0015867fc6524125ea2 https://github.com/bayaraa/d2gl/releases/download/$D2GL_VERSION/D2GL.$D2GL_VERSION.zip

set -euo pipefail

unzip -qo d2gl.zip -x '*.md' -d "$D2_DIR"
# A reinstall keeps the settings. New ones have sharp upscaling and smooth motion, the
# colors left as Blizzard made them. D2GL fills in the rest at its start.
ini="${D2_DIR}/d2gl.ini"
if [[ ! -f $ini ]]; then
    cat >"${ini}.part" <<'EOF'
[Screen]
fullscreen=true
[Graphic]
shader_preset=xbr\xbr-lv2-sharp.slangp
sharpen=true
fxaa=true
fxaa_preset=2
[Feature]
hd_cursor=true
motion_prediction=true
skip_intro=true
EOF
    mv -f "${ini}.part" "$ini"
fi
echo 'Settings: Ctrl+O in the game'
