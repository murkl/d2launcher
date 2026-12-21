#!/usr/bin/env bash

# @name QOL Mod Pack
# @description Adds Will Scarlet's mods for 1.13d, with PlugY and D2GL.
# @game diablo2
# @options -direct -txt
# @env QOL_COMMIT=b16211df1e5be2f3ca78ceaf8951e53bccd6dff2
# @download qol-pack.tar.gz 1191723c05cefd40e60d876c3b10a35e0ea09211062120253bbd2eecbd8ac0a2 https://codeload.github.com/whipowill/d2-plugy-qol/tar.gz/$QOL_COMMIT

set -euo pipefail

if [[ $D2_VERSION != 1.13d ]]; then
    echo 'The QOL Mod Pack requires Diablo II 1.13d.' >&2
    exit 1
fi
# Settings that are there stay.
kept=()
[[ ! -f ${D2_DIR}/qol.ini ]] || kept+=(--exclude='*/Diablo II/qol.ini')
# The PlugY.ini of the pack loads its mods, the one of the tweak PlugY none.
! grep -qis 'qol\.dll' "${D2_DIR}/PlugY.ini" || kept+=(--exclude='*/Diablo II/PlugY.ini')
tar -xzf qol-pack.tar.gz -C "$D2_DIR" --strip-components=2 --exclude='*/Diablo II/Backups' "${kept[@]}" \
    --wildcards '*/Diablo II'
# The game opens patch_d2.mpq, and beside it Wine ignores the pack's Patch_D2.mpq.
[[ ! -f ${D2_DIR}/Patch_D2.mpq ]] || mv -f "${D2_DIR}/Patch_D2.mpq" "${D2_DIR}/patch_d2.mpq"
echo 'Settings: qol.ini and PlugY.ini in the game folder'
