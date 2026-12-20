#!/usr/bin/env bash

# @name D2Stats
# @description Shows character stats and notifies of item drops.
# @game median-xl
# @conflicts d2mxlutils
# @wrapper d2stats.sh
# @env D2STATS_VERSION=5.1.1
# @download d2stats.zip 96d6db6925a1ed9be482603c020b874b127d057c0e893e9b0e5ddda65a178159 https://github.com/azadix/D2Stats/releases/download/$D2STATS_VERSION/D2Stats.zip
# @download AutoIt3.exe 8498900e57a490404e7ec4d8159bee29aed5852ae88bd484141780eaadb727bb https://raw.githubusercontent.com/azadix/D2Stats/fc576d1b49e7e79864bc9959bdc64884ba2deed3/vendor/AutoIt3.exe
# @download dxvk.tar.gz 18798917339c189a6b310f7f72a52fb85bbffc3b2c947b7934b5d271e522405c https://github.com/doitsujin/dxvk/releases/download/v3.2.1/dxvk-3.2.1.tar.gz

set -euo pipefail

# Starts D2Stats once and then the game, in the game folder, with the Wine that stands
# before Game.exe.
start() {
    local here="${PWD}/d2stats" wine='' word
    for word in "$@"; do
        [[ $word != Game.exe ]] || break
        wine="$word"
    done
    (
        cd "$here"
        "$wine" AutoIt3.exe unlock.au3 || echo "Unlocking the game failed with status $?"
        # Asked to take the focus itself, D2Stats waits in Proton for the pointer, which
        # the fullscreen game in front never lets go. The desktop gives it the focus instead.
        "$wine" reg add 'HKCU\Software\Wine\AppDefaults\D2Stats.exe\X11 Driver' /v UseTakeFocus /d N /f ||
            echo "Focus setting failed with status $?"
        WINEDLLOVERRIDES="${WINEDLLOVERRIDES:+${WINEDLLOVERRIDES};}d3d11,dxgi=n,b" "$wine" D2Stats.exe &
        # front.au3 is a fix, which tweak_fixes leaves out.
        [[ ! -f front.au3 ]] || "$wine" AutoIt3.exe front.au3 || echo "D2Stats did not open, status $?"
    ) </dev/null >"${here}/d2stats.log" 2>&1 &
    exec "$@"
}

# Installs D2Stats into the game folder.
setup() {
    local dir="${D2_DIR}/d2stats" item
    rm -rf "${dir}.part"
    mkdir -p "${dir}.part"
    unzip -q d2stats.zip -d "${dir}.part"
    # D2Stats holds back every key until its overlay is drawn. The Direct3D of Wine takes
    # over a second for that, DXVK a few milliseconds.
    tar -xzf dxvk.tar.gz -C "${dir}.part" --strip-components=2 --wildcards '*/x32/d3d11.dll' '*/x32/dxgi.dll'
    # Waiting for the display holds back the keys too, about a second each while the game
    # covers D2Stats: the desktop hardly draws a window nobody sees.
    echo 'dxgi.syncInterval = 0' >"${dir}.part/dxvk.conf"
    # The AutoIt D2Stats is built with, from its sources. It runs unlock.au3 and front.au3.
    install -m 644 AutoIt3.exe "${dir}.part/AutoIt3.exe"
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
; The game loads on behind its first window, and a thread of D2Stats can block it
; then. It is ready once it answers for a second.
Local $start = TimerInit(), $since = TimerInit(), $answer
While TimerDiff($since) < 1000
	If TimerDiff($start) > 60000 Then Exit 6
	$answer = DllCall("user32.dll", "lresult", "SendMessageTimeoutW", "hwnd", WinGetHandle("[CLASS:Diablo II]"), _
			"uint", 0, "wparam", 0, "lparam", 0, "uint", 0, "uint", 100, "dword_ptr*", 0)
	If @error Or Not $answer[0] Then $since = TimerInit()
	Sleep(20)
WEnd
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
}

# The game starts through it with its command, the launcher installs it without arguments.
if (($#)); then
    start "$@"
else
    setup
fi
