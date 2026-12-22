#!/usr/bin/env bash

# @name D2Stats
# @description Shows character stats and notifies of item drops.
# @game median-xl
# @wrapper self
# @open self
# @env D2STATS_VERSION=5.1.1
# @download d2stats.zip 96d6db6925a1ed9be482603c020b874b127d057c0e893e9b0e5ddda65a178159 https://github.com/azadix/D2Stats/releases/download/$D2STATS_VERSION/D2Stats.zip
# @download AutoIt3.exe 8498900e57a490404e7ec4d8159bee29aed5852ae88bd484141780eaadb727bb https://raw.githubusercontent.com/azadix/D2Stats/fc576d1b49e7e79864bc9959bdc64884ba2deed3/vendor/AutoIt3.exe
# @download dxvk.tar.gz 18798917339c189a6b310f7f72a52fb85bbffc3b2c947b7934b5d271e522405c https://github.com/doitsujin/dxvk/releases/download/v3.2.1/dxvk-3.2.1.tar.gz

set -euo pipefail

# Starts D2Stats once, in its folder, with the Wine given.
tool() {
    # Asked to take the focus itself, D2Stats waits in Proton for the pointer, which
    # the fullscreen game in front never lets go. The desktop gives it the focus instead,
    # until a fix of https://github.com/ValveSoftware/Proton/issues/10502.
    "$1" reg add 'HKCU\Software\Wine\AppDefaults\D2Stats.exe\X11 Driver' /v UseTakeFocus /d N /f ||
        echo "Focus setting failed with status $?"
    WINEDLLOVERRIDES="${WINEDLLOVERRIDES:+${WINEDLLOVERRIDES};}d3d11,dxgi=n,b" "$1" D2Stats.exe
}

# Starts D2Stats and then the game, in the game folder, with the Wine that stands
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
        tool "$wine" &
        # D2Stats takes the focus and the mouse from the game, the mouse by
        # https://bugs.winehq.org/show_bug.cgi?id=61045.
        "$wine" AutoIt3.exe front.au3 || {
            echo "D2Stats did not open, status $?"
            # D2Launcher shows it after the game.
            echo '! D2Stats did not open: Check d2stats/d2stats.log in the game folder. A Vulkan driver may be missing.' >&3
        }
    ) 3>&2 </dev/null >"${here}/d2stats.log" 2>&1 &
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
    install -m 644 AutoIt3.exe unlock.au3 front.au3 -t "${dir}.part"
    # D2Stats brings its sounds as wav for Linux, its default is mp3.
    printf '[General]\r\nuse-wav=1\r\n' >"${dir}.part/D2Stats.exe.ini"
    # Notifications stay on the screen until a release has
    # https://github.com/azadix/D2Stats/pull/37. The DLL is 5.1.1 built with its commit d898932.
    install -m 644 d2stats_ui.dll "${dir}.part/d2stats_ui.dll"
    # A reinstall keeps the settings, the notifier rules and the sounds.
    for item in D2Stats.exe.ini NotifierRules Sounds; do
        [[ ! -e ${dir}/${item} ]] || cp -RT "${dir}/${item}" "${dir}.part/${item}"
    done
    rm -rf "$dir"
    mv "${dir}.part" "$dir"
    echo 'Settings: Tweaks › D2Stats › Open'
}

# The game starts through it with its command, Open with open, the launcher installs it
# without arguments.
case ${1-} in
'') setup ;;
open) cd d2stats && tool "${WINE:?}" ;;
*) start "$@" ;;
esac
