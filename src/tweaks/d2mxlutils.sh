#!/usr/bin/env bash
# @name D2MXLUtils
# @description Notifies of item drops.
# @game median-xl
# @wrapper d2launcher/installed-tweaks/d2mxlutils.sh
# @env D2MXLUTILS_VERSION=v1.27.8
# @conflicts d2stats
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

# With arguments, as @wrapper calls it in the game folder, it
# starts D2MXLUtils once and then the game, the game alone where ptrace is limited.
if (($#)); then
    here="${PWD}/d2mxlutils"
    if ! ptrace_allowed; then
        echo 'D2MXLUtils not started. It requires kernel.yama.ptrace_scope=0.' >&2
        exec "$@"
    fi
    # Run in place, without FUSE, the AppImage stays where its updater replaces it.
    # The pipe to overlay.py closes with D2MXLUtils and ends it.
    BASH_ENV="${here}/apprun.sh" APPIMAGE_EXTRACT_AND_RUN=1 \
        flock -n "${here}/d2mxlutils.lock" "${here}/d2mxlutils.AppImage" \
        </dev/null >"${here}/d2mxlutils.log" 2>&1 \
        3> >(exec python3 -I "${here}/overlay.py") &
    # D2MXLUtils takes addresses above 2 GiB for errors, so the game gets lower ones.
    # Remove with a release of https://github.com/synonymouse/D2MXLUtils/pull/20.
    exec setarch --addr-compat-layout "$@"
fi

if ! ptrace_allowed; then
    echo '! Memory access required: Allow D2MXLUtils to read the game until the next reboot:'
    echo '    sudo sysctl kernel.yama.ptrace_scope=0'
    exit 1
fi

fetch() {
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL --connect-timeout 10 \
        --speed-limit 1024 --speed-time 60 "$@"
}

# The release of @env is checked against its sha256 here, another one against the sha256
# it lists.
version="$D2MXLUTILS_VERSION"
if [[ ! $version =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "D2MXLUTILS_VERSION=${version} is no release." >&2
    exit 1
fi
image="${D2_CACHE}/d2mxlutils-${version}.AppImage"
if [[ ! -f $image ]]; then
    if grep -qxF "# @env D2MXLUTILS_VERSION=${version}" "$0"; then
        sum=7805047c47e053ba39c29706e1708ddd136cd398f284ea3f79eb6f975a4de99f
    else
        sum="$(fetch "https://api.github.com/repos/synonymouse/D2MXLUtils/releases/tags/${version}" |
            jq -er '.assets[] | select(.name == "d2mxlutils.AppImage") | .digest | ltrimstr("sha256:")')"
    fi
    fetch -o "${image}.part" "https://github.com/synonymouse/D2MXLUtils/releases/download/${version}/d2mxlutils.AppImage"
    echo "${sum}  ${image}.part" | sha256sum -c --quiet
    mv -f "${image}.part" "$image"
fi
dir="${D2_DIR}/d2mxlutils"
rm -rf "${dir}.part"
mkdir -p "${dir}.part"
install -m 755 "$image" "${dir}.part/d2mxlutils.AppImage"
# bash reads this before AppRun, the script that starts the unpacked AppImage, after
# an update of D2MXLUtils too. The program gets the name Proton gives the windows of
# the game, so the desktop shows them all as one app.
cat >"${dir}.part/apprun.sh" <<'EOF'
if [[ ${0##*/} == AppRun ]]; then
    ln -sf d2mxlutils "${0%/*}/usr/bin/steam_app_${SteamAppId}"
    sed -i --follow-symlinks "s/^Exec=d2mxlutils$/Exec=steam_app_${SteamAppId}/" "${0%/*}"/*.desktop
fi
EOF
# GNOME refuses D2MXLUtils the focus for an opened panel, since it asks with the time
# of its own last input, older than that of the game. GNOME also keeps the window it
# last found under the pointer when only the input shape of another one grows, so a
# click into the panel would go to the game. A move makes it look again.
cat >"${dir}.part/overlay.py" <<'EOF'
"""Give the overlay of D2MXLUtils keys and clicks under GNOME only while a panel is open."""
import select
import sys
import time
from ctypes import (CDLL, CFUNCTYPE, POINTER, Structure, Union, byref, c_int, c_long, c_uint,
                    c_ulong, c_void_p, cast, string_at)

OVERLAY = b"D2MXLUtils Overlay"
FOCUS_TRIES, FOCUS_DELAY = 20, 0.015
# Seconds after the opening. GNOME takes over the input shape with the next picture of
# the window, so the first move can come too early.
MOVES = 0.06, 0.25
# On a scaled display, GNOME drops a move below one of its own pixels.
STEP = 4

PROPERTY_CHANGE, WINDOWS, SUBSTRUCTURE = 1 << 22, 1 << 19, 1 << 19 | 1 << 20
CREATED, PROPERTY, CLIENT_MESSAGE = 16, 28, 33
SHAPE_INPUT, SHAPE_SET, ANY_TYPE = 2, 0, 0


class WindowEvent(Structure):
    """A created window is the child, a changed property belongs to the window."""
    _fields_ = [("type", c_int), ("serial", c_ulong), ("send_event", c_int), ("display", c_void_p),
                ("window", c_ulong), ("child", c_ulong)]


class ShapeEvent(Structure):
    _fields_ = [("type", c_int), ("serial", c_ulong), ("send_event", c_int), ("display", c_void_p),
                ("window", c_ulong), ("kind", c_int), ("x", c_int), ("y", c_int),
                ("width", c_uint), ("height", c_uint), ("time", c_ulong), ("shaped", c_int)]


class ClientMessage(Structure):
    _fields_ = [("type", c_int), ("serial", c_ulong), ("send_event", c_int), ("display", c_void_p),
                ("window", c_ulong), ("message_type", c_ulong), ("format", c_int), ("data", c_long * 5)]


class Event(Union):
    _fields_ = [("type", c_int), ("any", WindowEvent), ("shape", ShapeEvent), ("client", ClientMessage),
                ("pad", c_long * 24)]


x11, xext = CDLL("libX11.so.6"), CDLL("libXext.so.6")
x11.XOpenDisplay.restype = c_void_p
x11.XDefaultRootWindow.restype = x11.XInternAtom.restype = c_ulong
display = c_void_p(x11.XOpenDisplay(None))
if not display:
    sys.exit("overlay.py: no display")
# A window can close between two calls, which by default ends the program.
ignore = CFUNCTYPE(c_int, c_void_p, c_void_p)(lambda *_: 0)
x11.XSetErrorHandler(ignore)
root = x11.XDefaultRootWindow(display)


def atom(name):
    return c_ulong(x11.XInternAtom(display, name, 0))


def prop(window, name):
    """The property as bytes, or as a list of numbers where it holds those."""
    kind, size, count, left, data = c_ulong(), c_int(), c_ulong(), c_ulong(), c_void_p()
    if x11.XGetWindowProperty(display, c_ulong(window), atom(name), c_long(0), c_long(4096), 0,
                              c_ulong(ANY_TYPE), byref(kind), byref(size), byref(count),
                              byref(left), byref(data)) or not data:
        return None
    if size.value == 32:
        value = cast(data, POINTER(c_ulong))[:count.value]
    else:
        value = string_at(data, count.value)
    x11.XFree(data)
    return value


def focused(window):
    return prop(root, b"_NET_ACTIVE_WINDOW") == [window]


def focus(window):
    """Ask without a time, which GNOME takes as now."""
    event = Event()
    event.client = ClientMessage(CLIENT_MESSAGE, 0, 1, display, window,
                                 atom(b"_NET_ACTIVE_WINDOW"), 32, (c_long * 5)(2, 0, 0, 0, 0))
    x11.XSendEvent(display, c_ulong(root), 0, c_long(SUBSTRUCTURE), byref(event))


def move(window):
    """Away and back at once, so the picture stays in place."""
    x, y, child = c_int(), c_int(), c_ulong()
    if x11.XTranslateCoordinates(display, c_ulong(window), c_ulong(root), 0, 0,
                                 byref(x), byref(y), byref(child)):
        x11.XMoveWindow(display, c_ulong(window), x.value + STEP, y)
        x11.XMoveWindow(display, c_ulong(window), x, y)


desktop = prop((prop(root, b"_NET_SUPPORTING_WM_CHECK") or [root])[0], b"_NET_WM_NAME")
if desktop not in (b"GNOME Shell", b"Mutter"):
    sys.exit()

base, error = c_int(), c_int()
if not xext.XShapeQueryExtension(display, byref(base), byref(error)):
    sys.exit("overlay.py: no shape extension")
x11.XSelectInput(display, c_ulong(root), c_long(WINDOWS))

overlays, panels, tasks = set(), set(), []
event = Event()


def recognize(window):
    if window not in overlays and prop(window, b"_NET_WM_NAME") == OVERLAY:
        overlays.add(window)
        xext.XShapeSelectInput(display, c_ulong(window), c_ulong(1))
        let_through(window)


def let_through(window):
    """D2MXLUtils does so only once the overlay shows, which takes the pointer from the game."""
    xext.XShapeCombineRectangles(display, c_ulong(window), SHAPE_INPUT, 0, 0, None, 0, SHAPE_SET, 0)


def opened(window):
    now = time.monotonic()
    tasks.append((now, focus_until_taken, window, FOCUS_TRIES))
    tasks.extend((now + after, move, window) for after in MOVES)


def focus_until_taken(window, tries):
    if tries and not focused(window):
        focus(window)
        tasks.append((time.monotonic() + FOCUS_DELAY, focus_until_taken, window, tries - 1))


while True:
    while x11.XPending(display):
        x11.XNextEvent(display, byref(event))
        if event.type == base.value and event.shape.kind == SHAPE_INPUT:
            if event.shape.shaped:
                tasks.clear()
                panels.discard(event.shape.window)
                if event.shape.width and event.shape.height:
                    panels.add(event.shape.window)
                    opened(event.shape.window)
            elif event.shape.window not in panels:
                # GTK takes the shape away at the first showing. For a panel that fits.
                let_through(event.shape.window)
        elif event.type == CREATED:
            overlays.discard(event.any.child)
            panels.discard(event.any.child)
            x11.XSelectInput(display, c_ulong(event.any.child), c_long(PROPERTY_CHANGE))
            recognize(event.any.child)
        elif event.type == PROPERTY:
            recognize(event.any.window)
    for task in [task for task in tasks if task[0] <= time.monotonic()]:
        tasks.remove(task)
        task[1](*task[2:])
    x11.XFlush(display)
    if x11.XPending(display):
        continue
    wait = max(0, min(task[0] for task in tasks) - time.monotonic()) if tasks else None
    if sys.stdin in select.select([sys.stdin, x11.XConnectionNumber(display)], [], [], wait)[0]:
        break
EOF
rm -rf "$dir"
mv "${dir}.part" "$dir"
if [[ ${XDG_CURRENT_DESKTOP:-} == *GNOME* ]] && ! command -v python3 >/dev/null; then
    echo '! Python required: Without it, the panels of D2MXLUtils take no keys and clicks on GNOME.'
fi
if ! ptrace_permanent; then
    echo '! Required after each reboot: Allow D2MXLUtils to read the game:'
    echo '    sudo sysctl kernel.yama.ptrace_scope=0'
    echo 'Or permanently: Any program of the user can then always read the memory of the others.'
    echo "    echo 'kernel.yama.ptrace_scope=0' | sudo tee /etc/sysctl.d/99-d2mxlutils.conf"
fi
