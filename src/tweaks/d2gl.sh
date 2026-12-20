#!/usr/bin/env bash
# @name D2GL
# @description Draws the game with OpenGL and adds shaders.
# @game diablo2
# @options -3dfx
# @provides glide3x.dll
# @env D2GL_VERSION=v1.3.3
# @conflicts cnc-ddraw
# @replaces GavinK88/d2gl-mxl-1.0
set -euo pipefail

fetch() {
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL --connect-timeout 10 \
        --speed-limit 1024 --speed-time 60 "$@"
}

# The release of @env is checked against its sha256 here, another one against the sha256
# it lists. Releases before mid-2025 list none.
version="$D2GL_VERSION"
if [[ ! $version =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "D2GL_VERSION=${version} is no release." >&2
    exit 1
fi
zip="${D2_CACHE}/d2gl-${version}.zip"
if [[ ! -f $zip ]]; then
    name="D2GL.${version}.zip"
    if grep -qxF "# @env D2GL_VERSION=${version}" "$0"; then
        sum=33862ab74f314f9e72f992dd8850f8bfd0d6533ef0e4a0015867fc6524125ea2
    else
        sum="$(fetch "https://api.github.com/repos/bayaraa/d2gl/releases/tags/${version}" |
            jq -r --arg name "$name" '.assets[] | select(.name == $name) | .digest // "" | ltrimstr("sha256:")')"
    fi
    fetch -o "${zip}.part" "https://github.com/bayaraa/d2gl/releases/download/${version}/${name}"
    [[ -z $sum ]] || echo "${sum}  ${zip}.part" | sha256sum -c --quiet
    mv -f "${zip}.part" "$zip"
fi
unzip -qo "$zip" -x '*.md' -d "$D2_DIR"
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
