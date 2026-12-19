#!/usr/bin/env bash
# @name PlugY
# @description Adds a shared and endless stash.
# @game diablo2
# @wrapper none
# @options none
# @conflicts none
# @settings none
set -euo pipefail

# plugy.free.fr serves no https, so each zip is checked against its sha256.
fetch() {
    curl --proto '=http' --proto-redir '=http' -fsSL --connect-timeout 10 \
        --speed-limit 1024 --speed-time 60 "$@"
}

while read -r sum name; do
    zip="${D2_CACHE}/${name}"
    printf '%s  %s\n' "$sum" "$zip" | sha256sum -c --quiet --status 2>/dev/null && continue
    fetch -o "${zip}.part" "http://plugy.free.fr/${name}"
    printf '%s  %s\n' "$sum" "${zip}.part" | sha256sum -c --quiet
    mv -f "${zip}.part" "$zip"
done <<'SUMS'
449ca7b84414ea8b48a54e1114e30795cdfbaeff6f41574c02395377c59b6741 PlugY_The_Survival_Kit_v14.03.zip
7a4ae9d0facb704b08befb54ef7c90d8a0b703a46bb6139adf35aa22e3a10e55 PlugY_The_Survival_Kit_v14.03_D2FilePatcher.zip
SUMS
# A reinstall keeps the settings, and those of the QOL Pack.
unzip -qo "${D2_CACHE}/PlugY_The_Survival_Kit_v14.03.zip" PlugY.dll 'PlugY/*' -d "$D2_DIR"
unzip -qn "${D2_CACHE}/PlugY_The_Survival_Kit_v14.03.zip" PlugY.ini -d "$D2_DIR"
# Up to 1.13d PlugY loads through D2gfx.dll, from 1.14 through Game.exe.
target="${D2_DIR}/D2gfx.dll"
[[ -f $target ]] || target="${D2_DIR}/Game.exe"
if ! grep -q 'PlugY.dll' "$target"; then
    unzip -qo "${D2_CACHE}/PlugY_The_Survival_Kit_v14.03_D2FilePatcher.zip" PatchD2File.exe -d "$D2_DIR"
    # The patcher asks before it writes, and only Yes installs PlugY.
    (cd "$D2_DIR" && "$WINE" PatchD2File.exe) || true
    rm -f "${D2_DIR}/PatchD2File.exe"
fi
if ! grep -q 'PlugY.dll' "$target"; then
    echo "PlugY not installed. ${target##*/} stays unchanged." >&2
    exit 1
fi
# Patched by the QOL Pack already, the file still counts as one of this tweak.
touch "$target"
echo 'Settings: PlugY.ini in the game folder'
