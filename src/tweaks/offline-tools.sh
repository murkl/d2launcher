#!/usr/bin/env bash

# @name Offline Tools
# @description Edits offline characters, items and stashes.
# @game median-xl
# @open offline-tools/MedianXLOfflineTools.exe
# @env OFFLINE_TOOLS_VERSION=0.6.6
# @env OFFLINE_TOOLS_DATA=2.14.6
# @download tools.7z bf4bb0bcd4f9551e7ade1a710c359185d5f1143dc322bd1ebea7c53fa59e6715 https://github.com/kambala-decapitator/MedianXLOfflineTools/releases/download/$OFFLINE_TOOLS_VERSION/MedianXLOfflineTools_$OFFLINE_TOOLS_VERSION.7z
# @download data.zip a64b66c2b26a59a3845915e6c479e2afda2845ca3e9bf123bc93b35b9dbf4502 https://github.com/kambala-decapitator/MedianXLOfflineTools/releases/download/$OFFLINE_TOOLS_VERSION/sigma-$OFFLINE_TOOLS_DATA.zip
# @download 7zr.exe e80db2dad715a6c5adabe292d31ed54e11f4e9b99ca349827b50573b175891bc https://github.com/ip7z/7zip/releases/download/26.06/7zr.exe

set -euo pipefail

# The release comes as 7z alone, which unzip and tar do not read.
"$WINE" 7zr.exe x -y -otools tools.7z >/dev/null
# The game data is named by its Median XL version.
unzip -q data.zip -d data
# The data is English alone, and the Russian one of the release belongs to an older game.
rm -rf tools/Resources/data/ru
# The data names its folder in lowercase, beside which Wine may miss the other.
cp -R data/resources/. tools/Resources/
# Shown in the title, the file still names an older version.
printf '%s' "$OFFLINE_TOOLS_DATA" >tools/Resources/data/version.txt
test -f tools/MedianXLOfflineTools.exe
# In a prefix set to Windows 7 the program asks whether it opens .d2s files, which
# Wine answers with an error.
"$WINE" reg add 'HKCU\Software\Wine\AppDefaults\MedianXLOfflineTools.exe' /v Version /d win10 /f >/dev/null

dir="${D2_DIR}/offline-tools"
rm -rf "${dir}.part"
mv tools "${dir}.part"
rm -rf "$dir"
mv "${dir}.part" "$dir"
echo 'Start: Tweaks › Offline Tools › Open'
