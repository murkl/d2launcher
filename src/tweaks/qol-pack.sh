#!/usr/bin/env bash
# Installs Will Scarlet's QOL Mod Pack for Diablo II 1.13d alone, with PlugY and D2GL.
set -euo pipefail

# The tested commit with the sha256 of its tarball. QOL_COMMIT names another,
# whose full hash vouches for its content.
tested=b16211df1e5be2f3ca78ceaf8951e53bccd6dff2
commit="${QOL_COMMIT:-$tested}"
if [[ ! $commit =~ ^[0-9a-f]{40}$ ]]; then
    echo 'QOL_COMMIT is the full hash of a commit.' >&2
    exit 1
fi
tarball="${D2_CACHE}/d2-plugy-qol-${commit}.tar.gz"

if [[ -f ${D2_DIR}/D2Sigma.dll ]]; then
    echo 'The QOL Pack runs on Diablo II alone.' >&2
    exit 1
fi
# D2gfx.dll of 1.13d, or the one the pack puts in its place.
case "$(sha256sum "${D2_DIR}/D2gfx.dll" 2>/dev/null | cut -d ' ' -f 1)" in
5197bee95da8c9f8adc7934d427674b17c63ee226e35e877449885e3431aa3f6 | \
    639165f35655f0be389fba88ae4be737b67afa1fe59f2e9d8a2f0b75af215027) ;;
*)
    echo 'The QOL Pack requires Diablo II 1.13d.' >&2
    exit 1
    ;;
esac
if [[ ! -f $tarball ]]; then
    curl --proto '=https' --proto-redir '=https' -fsSL -o "${tarball}.part" \
        "https://codeload.github.com/whipowill/d2-plugy-qol/tar.gz/${commit}"
    if [[ $commit == "$tested" ]]; then
        echo "1191723c05cefd40e60d876c3b10a35e0ea09211062120253bbd2eecbd8ac0a2  ${tarball}.part" | sha256sum -c --quiet
    fi
    mv -f "${tarball}.part" "$tarball"
fi
tar -xzf "$tarball" -C "$D2_DIR" --strip-components=2 --exclude='*/Diablo II/Backups' \
    "d2-plugy-qol-${commit}/Diablo II"
# The game opens patch_d2.mpq, and beside it Wine ignores the pack's Patch_D2.mpq.
[[ ! -f ${D2_DIR}/Patch_D2.mpq ]] || mv -f "${D2_DIR}/Patch_D2.mpq" "${D2_DIR}/patch_d2.mpq"
echo 'Starts with the launch options -3dfx -direct -txt.'
echo 'qol.ini and PlugY.ini hold its settings.'
