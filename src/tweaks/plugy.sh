#!/usr/bin/env bash

# @name PlugY
# @description Adds a shared stash with unlimited pages.
# @game diablo2
# @download plugy.zip 449ca7b84414ea8b48a54e1114e30795cdfbaeff6f41574c02395377c59b6741 http://plugy.free.fr/PlugY_The_Survival_Kit_v14.03.zip
# @download patcher.zip 7a4ae9d0facb704b08befb54ef7c90d8a0b703a46bb6139adf35aa22e3a10e55 http://plugy.free.fr/PlugY_The_Survival_Kit_v14.03_D2FilePatcher.zip

set -euo pipefail

# Settings that are there stay.
unzip -qo plugy.zip PlugY.dll 'PlugY/*' -d "$D2_DIR"
unzip -qn plugy.zip PlugY.ini -d "$D2_DIR"
# Up to 1.13d PlugY loads through D2gfx.dll, from 1.14 through Game.exe.
target="${D2_DIR}/D2gfx.dll"
[[ -f $target ]] || target="${D2_DIR}/Game.exe"
if ! grep -q 'PlugY.dll' "$target"; then
    unzip -qo patcher.zip PatchD2File.exe -d "$D2_DIR"
    # The patcher asks before it writes, and only Yes installs PlugY.
    (cd "$D2_DIR" && "$WINE" PatchD2File.exe) || true
    rm -f "${D2_DIR}/PatchD2File.exe"
fi
if ! grep -q 'PlugY.dll' "$target"; then
    echo "PlugY not installed. ${target##*/} stays unchanged." >&2
    exit 1
fi
# Patched before, the file still counts as one of this tweak.
touch "$target"
echo 'Settings: PlugY.ini in the game folder'
