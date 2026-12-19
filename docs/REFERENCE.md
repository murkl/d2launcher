# Reference

**?** in a menu opens this page at the section of the menu.

| Menu | Does |
| --- | --- |
| Play | Starts the game, after setting up what is missing |
| [Median XL](#median-xl) | Updates Median XL or installs another version |
| [Tweaks](#tweaks) | Installs, configures and uninstalls additions to the game |
| [Saves](#saves) | Exports and imports the saves |
| [Settings](#settings) | Configures and repairs the game, Wine and D2Launcher |

Two terms appear throughout:

- **Store**: the copies of Diablo II and Median XL that D2Launcher keeps to rebuild the game folder
- **Prefix**: the folder that holds the Windows environment of Wine, with its drive `C:` in `drive_c`

## Median XL

**Play** asks the Median XL server for a new version first. **Update** installs it, **Play &lt;version&gt;** starts the installed one. Without a connection or when the download fails, the installed version starts. The first start installs the newest version without a question.

- An update downloads only the files that changed and checks each against the sha1 the server names
- A file changed since the last update, or added by a tweak or by hand, is listed when the update names it. **Keep Mine** keeps it, **Replace** backs it up and replaces it
- A file that `keep` names is never listed, replaced or removed. Only a missing one comes back
- **Median XL › Check for Updates** asks the server at any time
- **Median XL › Choose Version** installs a stored version, the installed one too. It shows once a version is stored
- The store keeps the three newest versions of each channel and the installed one

## Diablo II Alone

Set `median_xl=false` in **Settings › Configuration** to play without Median XL, `median_xl=true` to return to it. The next **Play** rebuilds the game folder from the store, offline too.

- Saves and files that `keep` names stay, other changed files go into the backup, those of tweaks too
- Install the tweaks again after a switch
- The Median XL menu is hidden

## Tweaks

A tweak is a script that changes the game folder. The menu names its game, and one for the other game than `median_xl` chooses does not run. **Open** shows what a tweak does. **Install** and **Reinstall** show its script first, then run it. An installed tweak starts with the game. D2Launcher brings six:

| Tweak | Installs | Settings |
| --- | --- | --- |
| `cnc-ddraw` | cnc-ddraw for `-ddraw` | **Tweaks › cnc-ddraw › Settings**, `ddraw.ini` |
| `d2gl` | D2GL for `-3dfx`, for Diablo II alone | Ctrl+O in the game, `d2gl.ini` |
| `d2mxlutils` | D2MXLUtils for Median XL | Its own window, which also updates it |
| `d2stats` | D2Stats for Median XL | Its own window, `D2Stats.exe.ini` |
| `plugy` | PlugY 14.03 with a shared stash, for Diablo II alone | `PlugY.ini` |
| `qol-pack` | Will Scarlet's QOL Mod Pack with PlugY and D2GL, for Diablo II 1.13d alone | `qol.ini`, `PlugY.ini` |

### Installation

- `plugy` opens the patcher of PlugY, and **Yes** installs it
- `cnc-ddraw` starts in borderless fullscreen and keeps the aspect ratio. Alt+Enter in the game puts it in a window. In exclusive fullscreen, the picture can stay black after a change of windows
- `d2stats` needs a Vulkan driver. A reinstall keeps its settings, notifier rules and sounds
- `d2stats` lifts the memory protection of the running game, which D2Stats needs under Wine. Use it online at your own risk
- `d2mxlutils` needs permission to read the memory of the game. Without it, the tweak does not install and the game starts alone
- **Settings › Repair Game** removes all tweaks

Most distributions let a program read only the memory of programs it started itself. `d2mxlutils` needs this limit off. Turn it off for all programs of the user until the next reboot:

```sh
sudo sysctl kernel.yama.ptrace_scope=0
```

Alternatively, turn it off permanently. Takes effect at the next boot:

```sh
echo 'kernel.yama.ptrace_scope=0' | sudo tee /etc/sysctl.d/99-d2mxlutils.conf
```

**Note:** _With the limit off, any program of the user can read the memory of the others, such as a browser or a password manager. Delete the file to turn the limit on again at the next boot._

### Game Start

**Play** adds the launch options of the enabled tweaks to `launch_options`, which stays as it is.

- `cnc-ddraw` sets `-ddraw` and `d2gl` sets `-3dfx`, in place of the one in `launch_options`
- **Disable** in a tweak stops it from starting with the game, its files stay. **Enable** brings it back
- Enabling a tweak disables the ones it conflicts with, such as `cnc-ddraw` and `d2gl`
- `plugy` is part of the game files and always starts
- The game and the windows of its tweaks, such as D2Stats, are one app with the icon of D2Launcher. Switch between them as between the windows of an app, on GNOME with Alt and the key above Tab

### D2GL

**Play** installs `d2gl` by itself when `-3dfx` finds no `glide3x.dll`, offline once it is downloaded. Without a `d2gl.ini`, it starts with these settings:

- Fullscreen. Alt+Enter in the game puts it in a window. Start in a window with `-fullscreen false` in `launch_options`, for Diablo II alone with `fullscreen=false` in `d2gl.ini`
- Sharp upscaling, Sharpen and FXAA
- HD cursor and Motion Prediction
- No intro

### Widescreen

The picture keeps its aspect ratio, with black bars beside a 4:3 one. Stretch it to the whole screen:

- `cnc-ddraw`: turn off **Maintain aspect ratio** in **Tweaks › cnc-ddraw › Settings**
- `d2gl`: press Ctrl+O in the game and turn on **Horizontal** in **Graphics › Stretched Viewport**
- D2GL of Median XL: set `stretched_viewport=true` in `d2gl.ini`, or turn it on in the game under the graphics settings of Median XL

`qol-pack` plays in a widescreen resolution already. The other tweaks leave the picture as it is.

### Uninstallation

**Uninstall** in a tweak moves its files to the backup and restores the files of Diablo II and Median XL it replaced.

- Installed tweaks that share files with it are installed again. The backup takes their files first
- Files `keep` names stay
- Settings written while playing, such as `d2gl.ini`, stay
- Without the button, run **Settings › Repair Game** once and install the tweaks again
- **Play** installs `d2gl` again while `-3dfx` needs it

### Versions

A tweak installs a tested version. Set another in **Settings › Configuration**, one line per tweak, then install the tweak again:

| Tweak | Line | Versions |
| --- | --- | --- |
| `cnc-ddraw` | `tweak_env=CNC_DDRAW_VERSION=v7.1.0.0` | [Releases](https://github.com/FunkyFr3sh/cnc-ddraw/releases) |
| `d2gl` | `tweak_env=D2GL_VERSION=v1.3.3` | [Releases](https://github.com/bayaraa/d2gl/releases) |
| `d2mxlutils` | `tweak_env=D2MXLUTILS_VERSION=v1.27.8` | [Releases](https://github.com/synonymouse/D2MXLUtils/releases) |
| `d2stats` | `tweak_env=D2STATS_VERSION=5.1.1` | [Releases](https://github.com/azadix/D2Stats/releases) |
| `qol-pack` | `tweak_env=QOL_COMMIT=<full hash>` | [Commits](https://github.com/whipowill/d2-plugy-qol/commits/master) |

### Custom Tweaks

A custom tweak is `~/.d2launcher/tweaks/<name>.sh`. It replaces a tweak of the same name. Comments before its first code describe it. Every key is required, `none` stands for no value:

```sh
#!/usr/bin/env bash
# @description Installs Tool.
# @game median-xl
# @launch tool/tool.sh %command%
# @conflicts d2stats
# @settings tool/settings.exe
```

| Key | Holds |
| --- | --- |
| `@description` | What the menu shows |
| `@game` | `median-xl`, `diablo2` or `all` |
| `@launch` | Launch options it needs, a program in the game folder by its path there |
| `@conflicts` | Name of a tweak that does not start together with it. One per line. One of the two is enough |
| `@settings` | Windows program that **Settings** in the tweak opens, by its path in the game folder |

It runs in a folder of its own, with these variables:

| Variable | Holds |
| --- | --- |
| `D2_DIR` | The game folder |
| `D2_CACHE` | A folder for downloads that stays between runs |
| `WINE` | Wine that runs the game |
| `WINEPREFIX` | Wine prefix of the game |

A line `tweak_env=NAME=value` in the configuration adds another. What the tweak prints to standard output shows after **Install**, each line a paragraph, a line indented by four spaces in monospace under the one before. A failure shows the end of all it printed.

## Saves

The saves of Median XL and Diablo II lie apart:

| Game | Saves |
| --- | --- |
| Median XL | `drive_c/users/<user>/AppData/Roaming/MedianXL` in the prefix |
| Diablo II | `drive_c/users/<user>/Saved Games/Diablo II` in the prefix |
| Diablo II before 1.14 | `save` in the game folder |

- **Saves › Export** packs the saves into a zip named by game, version and date. It shows once there are saves
- **Saves › Import** unpacks one after it backed up the current saves. Saves of the same name are replaced, the others stay

## Settings

An entry shows only where it applies.

| Entry | Does |
| --- | --- |
| Configuration | Edits `~/.d2launcher/d2launcher.conf` |
| Wine Configuration | Opens the Wine configuration of the prefix |
| Run Program | Runs a Windows program in the prefix |
| Repair Game | Rebuilds the game folder from the store |
| Reinstall Wine | Downloads the bundled Wine again |
| Update D2Launcher | Installs the newest release, without a package manager |

How D2Launcher updates depends on its installation:

- From the AUR, the package manager updates it. **Update D2Launcher** does not show
- Unpacked from a release, it shows a notification at the start when a new one is out. **Update D2Launcher** downloads it, checks its sha256, installs it and restarts

### Configuration

`~/.d2launcher/d2launcher.conf` holds the settings. A line is `setting=value`, a line starting with `#` is a comment, and `~/` stands for the home folder. A setting left out or empty keeps its default, `launch_options=%command%` starts the game without options. A mistake opens the editor again with its line. An empty file returns to the defaults.

| Setting | Default | Meaning |
| --- | --- | --- |
| `launch_options` | `-3dfx` | Command line of Diablo II, as in Steam |
| `wine` | empty, the bundled Wine | Wine that runs the game, such as `/usr/bin/wine` |
| `wine_version` | empty, the tested release | Release of [Kron4ek's Wine-Builds](https://github.com/Kron4ek/Wine-Builds/releases) for the bundled Wine, such as `11.23` |
| `prefix` | `~/.d2launcher/wineprefix` | Wine prefix of the game, an absolute path |
| `median_xl` | `true` | Median XL on top of Diablo II |
| `channel` | `public` | Median XL channel, `public` or `beta` |
| `keep` | empty | File in the game folder that Median XL updates leave untouched, such as `ddraw.ini`. One per line |
| `tweak_env` | empty, the tested versions | Another version of a tweak, such as `tweak_env=D2GL_VERSION=v1.3.3`. One per line, [all tweaks](#versions) |

### Launch Options

`%command%` stands for the game, as in Steam. Without it, the options are the game's arguments.

| Launch Options | Starts |
| --- | --- |
| `-3dfx` | D2GL, which Median XL brings |
| `-ddraw` | D2GL over DirectDraw |
| `-3dfx -fullscreen false` | Median XL in a window |
| `-3dfx -skiptobnet` | At the Median XL login |
| `-3dfx -ns` | Without sound |
| `gamemoderun %command% -3dfx` | With GameMode |
| `prime-run %command% -3dfx` | On the NVIDIA card of a laptop |
| `PULSE_LATENCY_MSEC=120 %command% -3dfx` | Without crackling sound |
| `gamescope -w 1920 -h 1080 -f -- %command% -3dfx` | In gamescope |
| `WINEDEBUG=warn+all %command% -3dfx` | With more of Wine in the log |

**Note:** _No shell runs the options. They split at spaces, and D2Launcher refuses quotes and ``; & | < > $ ` \ ( ) { }``. A program in front of `%command%` has to be installed._

## Wine

The bundled Wine is Proton in the WoW64 build of [Kron4ek](https://github.com/Kron4ek/Wine-Builds). It needs x86_64 and glibc. On other systems, such as NixOS or Alpine Linux, set `wine` to another Wine. `wine_version` names another release of Kron4ek. D2Launcher checks the tested one against its sha256 and its version, another against the sha256 its release lists. Another Wine backs up the saves at its first use, then updates the prefix and takes the saves along.

D2Launcher keeps Wine apart from the system:

- Wine variables of the shell, such as `WINEDLLOVERRIDES`, stay away from the game. Set the ones it needs in `launch_options`
- `WINEDLLOVERRIDES` in `launch_options` replaces the one of D2Launcher and needs `ddraw=n,b` for `-ddraw`
- Windows programs get no menu entries or file types in the desktop

## Repair

- The store holds Diablo II as copied. A missing game folder comes back from there on **Restore**
- **Settings › Repair Game** rebuilds the game folder from the store, with the installed Median XL when it is on. Saves and the files named in `keep` stay unchanged, other changed files move to the backup
- Install the tweaks again after a repair

## Log

Each start writes `~/.d2launcher/logs/d2launcher.log`, the four starts before it stay as `d2launcher.log.1` to `.4`. A line holds the time, its source and what happened. The source is `launcher`, `wine`, `game` or `tweak`:

```
2026-10-21 11:15:09  launcher  Starting gamemoderun /home/player/.d2launcher/bin/wine/bin/wine Game.exe -3dfx
2026-10-21 11:15:10  game      0130:err:ole:CoMarshalInterface Failed to marshal the interface
```

Wine leaves out its fixme lines.

## Files

| Path | Holds |
| --- | --- |
| `~/.d2launcher/d2launcher.conf` | The settings |
| `~/.d2launcher/logs` | The logs of the last five starts |
| `~/.d2launcher/bin/diablo2` | The game, with Median XL as `median_xl` sets it |
| `~/.d2launcher/bin/wine` | The bundled Wine |
| `~/.d2launcher/patches` | Diablo II and the stored Median XL versions, each file once |
| `~/.d2launcher/tweaks` | Custom tweaks |
| `~/.d2launcher/wineprefix` | The Wine prefix with the saves |
| `~/.d2launcher/backup` | The saves before an import or a new Wine, and the files Replace, Repair, Uninstall or a switch of `median_xl` set aside, each under its date |
| `~/.cache/d2launcher/tweaks` | The downloads of the tweaks |
| `~/.local/share/applications/d2launcher.local.desktop` | The menu entry of a copy unpacked by hand |

## Steam Deck

- Add **Diablo II** in Steam under **Add a Non-Steam Game** for Game Mode. It runs without a compatibility tool
- A Diablo II folder on the microSD card shows up under `/run/media` when choosing the folder

## Troubleshooting

| Problem | Solution |
| --- | --- |
| Diablo II asks for its disc | Copy every `.mpq` of the discs into `~/.d2launcher/bin/diablo2` and name each in `keep` |
| The game shows no picture | Install the OpenGL driver of the graphics card. The log names what Wine missed |
| The Blizzard installer keeps **Agree** greyed out | Install Wine Gecko in the Wine that runs the installer |
| The window is cut off in COSMIC | Float it with Super+G |

## Uninstall

Remove the package `d2launcher` with the package manager, or delete the unpacked folder. The game and the settings stay.

> [!CAUTION]
> The next command deletes the game, the settings, the backups and the saves. Export the saves first.

Delete the data of D2Launcher:

```sh
rm -rf ~/.d2launcher ~/.cache/d2launcher ~/.local/share/applications/d2launcher.local.desktop
```
