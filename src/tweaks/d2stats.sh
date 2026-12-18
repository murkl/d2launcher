#!/usr/bin/env bash
# @description Installs D2Stats, which starts with the game.
# @game Median XL
# @launch D2Stats/d2stats.sh %command%
set -euo pipefail

# With arguments, as the launch options call the copy in the game folder, it
# starts D2Stats once and then the game, with the Wine that stands before Game.exe.
if (($#)); then
    here="$(dirname "$(readlink -f "$0")")"
    wine=''
    for word in "$@"; do
        [[ $word != Game.exe ]] || break
        wine="$word"
    done
    (
        cd "$here"
        "$wine" D2Stats.exe &
        "$wine" AutoIt3.exe unlock.au3 || echo "Unlocking the game failed with status $?"
    ) </dev/null >"${here}/d2stats.log" 2>&1 &
    exec "$@"
fi

fetch() {
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL --connect-timeout 10 \
        --speed-limit 1024 --speed-time 60 "$@"
}

# The tested release with the sha256 of its zip. D2STATS_VERSION names another,
# checked against the sha256 its release lists.
tested=5.1.1
version="${D2STATS_VERSION:-$tested}"
if [[ ! $version =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo 'D2STATS_VERSION is a release, such as 5.1.1.' >&2
    exit 1
fi
zip="${D2_CACHE}/d2stats-${version}.zip"
if [[ ! -f $zip ]]; then
    if [[ $version == "$tested" ]]; then
        sum=96d6db6925a1ed9be482603c020b874b127d057c0e893e9b0e5ddda65a178159
    else
        sum="$(fetch "https://api.github.com/repos/azadix/D2Stats/releases/tags/${version}" |
            jq -er '.assets[] | select(.name == "D2Stats.zip") | .digest | ltrimstr("sha256:")')"
    fi
    fetch -o "${zip}.part" "https://github.com/azadix/D2Stats/releases/download/${version}/D2Stats.zip"
    echo "${sum}  ${zip}.part" | sha256sum -c --quiet
    mv -f "${zip}.part" "$zip"
fi

# The AutoIt D2Stats is built with, from its sources. It runs unlock.au3.
commit=fc576d1b49e7e79864bc9959bdc64884ba2deed3
autoit="${D2_CACHE}/autoit3-${commit}.exe"
if [[ ! -f $autoit ]]; then
    fetch -o "${autoit}.part" "https://raw.githubusercontent.com/azadix/D2Stats/${commit}/vendor/AutoIt3.exe"
    echo "8498900e57a490404e7ec4d8159bee29aed5852ae88bd484141780eaadb727bb  ${autoit}.part" | sha256sum -c --quiet
    mv -f "${autoit}.part" "$autoit"
fi

dir="${D2_DIR}/D2Stats"
rm -rf "${dir}.part"
mkdir -p "${dir}.part"
unzip -q "$zip" -d "${dir}.part"
install -m 644 "$autoit" "${dir}.part/AutoIt3.exe"
install -m 755 "$0" "${dir}.part/d2stats.sh"
# D2Stats brings its sounds as wav for Linux, its default is mp3.
printf '[General]\r\nuse-wav=1\r\n' >"${dir}.part/D2Stats.exe.ini"
# Game.exe denies every program access to itself, and Wine lets no privilege past
# that. Its owner may still replace the list, once the game window is there.
cat >"${dir}.part/unlock.au3" <<'EOF'
#NoTrayIcon
Opt("MustDeclareVars", 1)

Local Const $WRITE_DAC = 0x40000, $DACL_SECURITY_INFORMATION = 4
; Every access for administrators, which every program of the prefix is
Local Const $ACCESS = "D:(A;;0x1FFFFF;;;BA)"

If Not WinWait("[CLASS:Diablo II]", "", 300) Then Exit 2
Local $pid = WinGetProcess("[CLASS:Diablo II]")
Local $game = DllCall("kernel32.dll", "handle", "OpenProcess", "dword", $WRITE_DAC, "bool", False, "dword", $pid)
If @error Or Not $game[0] Then Exit 3
Local $list = DllCall("advapi32.dll", "bool", "ConvertStringSecurityDescriptorToSecurityDescriptorW", _
		"wstr", $ACCESS, "dword", 1, "ptr*", 0, "ptr", 0)
If @error Or Not $list[0] Then Exit 4
Local $set = DllCall("advapi32.dll", "bool", "SetKernelObjectSecurity", _
		"handle", $game[0], "dword", $DACL_SECURITY_INFORMATION, "ptr", $list[3])
If @error Or Not $set[0] Then Exit 5
EOF
# A reinstall keeps the settings, the notifier rules and the sounds.
for item in D2Stats.exe.ini NotifierRules Sounds; do
    [[ ! -e ${dir}/${item} ]] || cp -RT "${dir}/${item}" "${dir}.part/${item}"
done
rm -rf "$dir"
mv "${dir}.part" "$dir"
echo 'Starts with the game.'
