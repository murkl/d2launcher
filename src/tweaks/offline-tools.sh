#!/usr/bin/env bash

# @name Offline Tools
# @description Edits offline characters, items and stashes.
# @game median-xl
# @open offline-tools/MedianXLOfflineTools.exe
# @env OFFLINE_TOOLS_VERSION=0.6.6
# @env OFFLINE_TOOLS_DATA=2.14.6

set -euo pipefail

fetch() {
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL --connect-timeout 10 \
        --speed-limit 1024 --speed-time 60 "$@"
}

# A file of a release on GitHub into the cache: name in the cache, repository, tag,
# file and its sha256. Without one, the sha256 its release lists counts.
asset() {
    local path="${D2_CACHE}/$1" sum="$5"
    [[ ! -f $path ]] || return 0
    if [[ -z $sum ]]; then
        sum="$(fetch "https://api.github.com/repos/$2/releases/tags/$3" |
            jq -er --arg name "$4" '.assets[] | select(.name == $name) | .digest // empty | ltrimstr("sha256:")')" ||
            { echo "No $4 with a sha256 in the release $3." >&2 && exit 1; }
    fi
    fetch -o "${path}.part" "https://github.com/$2/releases/download/$3/$4"
    echo "${sum}  ${path}.part" | sha256sum -c --quiet
    mv -f "${path}.part" "$path"
}

# Whether a variable has the value of @env, whose sha256 stands here.
tested() {
    grep -qxF "# @env $1=${!1}" "$0"
}

version="$OFFLINE_TOOLS_VERSION"
sum=''
! tested OFFLINE_TOOLS_VERSION || sum=bf4bb0bcd4f9551e7ade1a710c359185d5f1143dc322bd1ebea7c53fa59e6715

# The game data, named by its Median XL version and part of the same release.
data="$OFFLINE_TOOLS_DATA"
data_sum=''
[[ -z $sum ]] || ! tested OFFLINE_TOOLS_DATA || data_sum=a64b66c2b26a59a3845915e6c479e2afda2845ca3e9bf123bc93b35b9dbf4502

if [[ ! $version =~ ^[A-Za-z0-9._-]+$ || ! $data =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "OFFLINE_TOOLS_VERSION=${version} is no release or OFFLINE_TOOLS_DATA=${data} no Median XL version." >&2
    exit 1
fi
repo=kambala-decapitator/MedianXLOfflineTools
archive="offline-tools-${version}.7z"
zip="offline-tools-${version}-data-${data}.zip"
unpacker=7zr-26.06.exe
asset "$archive" "$repo" "$version" "MedianXLOfflineTools_${version}.7z" "$sum"
asset "$zip" "$repo" "$version" "sigma-${data}.zip" "$data_sum"
asset "$unpacker" ip7z/7zip 26.06 7zr.exe e80db2dad715a6c5adabe292d31ed54e11f4e9b99ca349827b50573b175891bc

# The release comes as 7z alone, which unzip and tar do not read.
cp "${D2_CACHE}/${archive}" tools.7z
"$WINE" "${D2_CACHE}/${unpacker}" x -y -otools tools.7z >/dev/null
unzip -q "${D2_CACHE}/${zip}" -d data
# The data is English alone, and the Russian one of the release belongs to an older game.
rm -rf tools/Resources/data/ru
# The data names its folder in lowercase, beside which Wine may miss the other.
cp -R data/resources/. tools/Resources/
# Shown in the title, the file still names an older version.
printf '%s' "$data" >tools/Resources/data/version.txt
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
