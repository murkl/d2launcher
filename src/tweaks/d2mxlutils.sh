#!/usr/bin/env bash

# @name D2MXLUtils
# @description Shows character stats, filters loot and notifies of item drops.
# @game median-xl
# @conflicts d2stats
# @wrapper self
# @open self
# @env D2MXLUTILS_VERSION=v1.27.8
# @download d2mxlutils.AppImage 7805047c47e053ba39c29706e1708ddd136cd398f284ea3f79eb6f975a4de99f https://github.com/synonymouse/D2MXLUtils/releases/download/$D2MXLUTILS_VERSION/d2mxlutils.AppImage

# D2Stats hangs beside D2MXLUtils, which drops signals Wine sends to the game, and
# both write their code to the same place in it. Remove @conflicts with a release of
# https://github.com/synonymouse/D2MXLUtils/pull/24 and pull/25.

set -euo pipefail

# D2MXLUtils reads the game through ptrace, which Yama limits to parents.
ptrace_allowed() {
    [[ "$(cat /proc/sys/kernel/yama/ptrace_scope 2>/dev/null || echo 0)" == 0 ]]
}

# Whether the permission outlasts a reboot, by the files as systemd applies them.
ptrace_permanent() {
    local value
    [[ -e /proc/sys/kernel/yama/ptrace_scope ]] || return 0
    value="$(systemd-analyze cat-config sysctl.d 2>/dev/null |
        sed -nE 's|^[[:space:]]*-?kernel[./]yama[./]ptrace_scope[[:space:]]*=[[:space:]]*([0-9]+).*|\1|p' |
        tail -n 1)"
    [[ $value == 0 ]]
}

# Starts D2MXLUtils once, in the game folder.
tool() {
    local here="${PWD}/d2mxlutils"
    # Run in place, without FUSE, the AppImage stays where its updater replaces it.
    # The pipe closes with D2MXLUtils and ends overlay.py.
    BASH_ENV="${here}/apprun.sh" APPIMAGE_EXTRACT_AND_RUN=1 \
        flock -n "${here}/d2mxlutils.lock" "${here}/d2mxlutils.AppImage" \
        </dev/null >"${here}/d2mxlutils.log" 2>&1 \
        3> >(exec python3 -I "${here}/overlay.py")
}

# Starts D2MXLUtils and then the game, in the game folder, the game alone where ptrace
# is limited.
start() {
    if ! ptrace_allowed; then
        echo 'D2MXLUtils not started. It requires kernel.yama.ptrace_scope=0.' >&2
        local text code='<span background="#808080" background_alpha="25%"> <tt>'
        printf -v text '%s\n\n%s\n%s\n%s%s</tt> </span>\n\n%s\n%s\n%s%s</tt> </span>' \
            '<b>D2MXLUtils not started</b>' \
            '<span foreground="#FFFFFF" background="#C8401A"><b> ⚠ Memory access required </b></span>' \
            'Allow D2MXLUtils to read the game until the next reboot:' "$code" 'sudo sysctl kernel.yama.ptrace_scope=0' \
            '<b>Or permanently</b>' 'Every program of the user can then read the memory of all others.' \
            "$code" "echo 'kernel.yama.ptrace_scope=0' | sudo tee /etc/sysctl.d/99-d2mxlutils.conf"
        # Markup as in the dialogs of D2Launcher, and the name Proton gives the windows of the
        # game, so the desktop shows the dialog with them.
        (exec -a "steam_app_${SteamAppId-}" zenity --info --title='' --width=720 --text="$text") || true
        exec "$@"
    fi
    tool &
    # D2MXLUtils takes addresses above 2 GiB for errors, so the game gets lower ones.
    # Remove with a release of https://github.com/synonymouse/D2MXLUtils/pull/20.
    exec setarch --addr-compat-layout "$@"
}

# Installs D2MXLUtils into the game folder.
setup() {
    local dir
    dir="${D2_DIR}/d2mxlutils"
    rm -rf "${dir}.part"
    mkdir -p "${dir}.part"
    install -m 755 d2mxlutils.AppImage "${dir}.part/d2mxlutils.AppImage"
    # On GNOME the panels of D2MXLUtils take no keys and clicks without it. The keys come with
    # a release of https://github.com/synonymouse/D2MXLUtils/pull/26, the clicks with a fix
    # in GNOME.
    install -m 644 overlay.py "${dir}.part/overlay.py"
    # bash reads this before AppRun, the script that starts the unpacked AppImage, after
    # an update of D2MXLUtils too. The program gets the name Proton gives the windows of
    # the game, so the desktop shows them all as one app.
    cat >"${dir}.part/apprun.sh" <<'EOF'
if [[ ${0##*/} == AppRun ]]; then
    ln -sf d2mxlutils "${0%/*}/usr/bin/steam_app_${SteamAppId}"
    sed -i --follow-symlinks "s/^Exec=d2mxlutils$/Exec=steam_app_${SteamAppId}/" "${0%/*}"/*.desktop
fi
EOF
    rm -rf "$dir"
    mv "${dir}.part" "$dir"
    if [[ ${XDG_CURRENT_DESKTOP:-} == *GNOME* ]] && ! command -v python3 >/dev/null; then
        echo '! Python required: Install Python for keys and clicks in the D2MXLUtils panels on GNOME.'
    fi
    if ! ptrace_permanent; then
        echo '! Required after each reboot: Allow D2MXLUtils to read the game:'
        echo '    sudo sysctl kernel.yama.ptrace_scope=0'
        echo 'Or permanently: Every program of the user can then read the memory of all others.'
        echo "    echo 'kernel.yama.ptrace_scope=0' | sudo tee /etc/sysctl.d/99-d2mxlutils.conf"
    elif ! ptrace_allowed; then
        echo '! Memory access required: Allow D2MXLUtils to read the game until the next reboot:'
        echo '    sudo sysctl kernel.yama.ptrace_scope=0'
    fi
}

# The game starts through it with its command, Open with open, the launcher installs it
# without arguments.
case ${1-} in
'') setup ;;
open) tool ;;
*) start "$@" ;;
esac
