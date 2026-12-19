# Reference

**?** in a menu opens this page at the section of the menu.

| Menu | Does |
| --- | --- |
| Play | Starts the game with the enabled tweaks, after setting up what is missing |
| [Median XL](#median-xl) | Updates Median XL or installs another version |
| [Tweaks](#tweaks) | Installs, configures and uninstalls additions to the game |
| [Saves](#saves) | Exports and imports the saves |
| [Settings](#settings) | Configures the game, Wine and D2Launcher |

Two terms appear throughout:

- **Store**: the copies of Diablo II and Median XL that D2Launcher keeps to rebuild the game folder
- **Prefix**: the folder that holds the Windows environment of Wine, with its drive `C:` in `drive_c`

## Median XL

**Play** asks the Median XL server for a new version first. **Update** installs it, **Play &lt;version&gt;** starts the installed one. Without a connection or when the download fails, the installed version starts. The first start installs the newest version without a question.

- An update downloads only the files that changed and checks each against the sha1 the server names
- A file changed since the last update, or added by a tweak or by hand, is listed when the update names it. **Keep Mine** keeps it, **Replace** backs it up and replaces it
- A file that `keep` names is never listed, replaced or removed. Only a missing one comes back
- **Median XL** lists the stored versions. **Install** installs the one selected, the installed one too
- **Check for Updates** asks the server at any time. Without a stored version, **Install** does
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
| cnc-ddraw | DirectDraw renderer for `-ddraw` | **Tweaks › cnc-ddraw › Settings**, `ddraw.ini` |
| D2GL | OpenGL renderer for `-3dfx`, for Diablo II alone | Ctrl+O in the game, `d2gl.ini` |
| D2MXLUtils | Drop notifier for Median XL | Its own window, which also updates it |
| D2Stats | Character stats and drop notifier for Median XL | Its own window, `D2Stats.exe.ini` |
| PlugY | PlugY 14.03 with a shared stash, for Diablo II alone | `PlugY.ini` |
| QOL Mod Pack | Will Scarlet's QOL Mod Pack with PlugY and D2GL, for Diablo II 1.13d alone | `qol.ini`, `PlugY.ini` |

### Installation

- PlugY opens its patcher, and **Yes** installs it
- cnc-ddraw starts in borderless fullscreen and keeps the aspect ratio. Alt+Enter in the game puts it in a window. In exclusive fullscreen, the picture can stay black after a change of windows
- D2Stats needs a Vulkan driver. A reinstall keeps its settings, notifier rules and sounds
- D2Stats lifts the memory protection of the running game, which it needs under Wine. Use it online at your own risk
- D2MXLUtils needs permission to read the memory of the game. Without it, the tweak does not install and the game starts alone
- **Settings › Reset Game Folder** removes all tweaks

Most distributions let a program read only the memory of programs it started itself. D2MXLUtils needs this limit off. Turn it off for all programs of the user until the next reboot:

```sh
sudo sysctl kernel.yama.ptrace_scope=0
```

Alternatively, turn it off permanently. Takes effect at the next boot:

```sh
echo 'kernel.yama.ptrace_scope=0' | sudo tee /etc/sysctl.d/99-d2mxlutils.conf
```

**Note:** _With the limit off, any program of the user can read the memory of the others, such as a browser or a password manager. Delete the file to turn the limit on again at the next boot._

### Game Start

**Play** starts the game with the programs and options of the enabled tweaks.

- Each option counts once. The one of a tweak replaces the one in `game_options` and the default, such as `-ddraw` of cnc-ddraw the `-3dfx`
- **Disable** in a tweak stops it from starting with the game, its files stay. **Enable** brings it back
- Enabling a tweak disables the ones it conflicts with, such as cnc-ddraw and D2GL or D2Stats and D2MXLUtils
- PlugY is part of the game files and always starts
- The game and the windows of its tweaks, such as D2Stats, are one app with the icon of D2Launcher. Switch between them as between the windows of an app, on GNOME with Alt and the key above Tab. A Wine other than Proton and programs such as gamescope show their own icon

### D2GL

**Play** installs D2GL by itself when `-3dfx` finds no `glide3x.dll`, offline once it is downloaded. Without a `d2gl.ini`, it starts with these settings:

- Fullscreen. Alt+Enter in the game puts it in a window. Start in a window with `game_options=-fullscreen false`, for Diablo II alone with `fullscreen=false` in `d2gl.ini`
- Sharp upscaling, Sharpen and FXAA
- HD cursor and Motion Prediction
- No intro

### Widescreen

The picture keeps its aspect ratio, with black bars beside a 4:3 one. Stretch it to the whole screen:

- cnc-ddraw: turn off **Maintain aspect ratio** in **Tweaks › cnc-ddraw › Settings**
- D2GL: press Ctrl+O in the game and turn on **Horizontal** in **Graphics › Stretched Viewport**
- D2GL of Median XL: set `stretched_viewport=true` in `d2gl.ini`, or turn it on in the game under the graphics settings of Median XL

The QOL Mod Pack plays in a widescreen resolution already. The other tweaks leave the picture as it is.

### Uninstallation

**Uninstall** in a tweak moves its files to the backup and restores the files of Diablo II and Median XL it replaced.

- Installed tweaks that share files with it are installed again. The backup takes their files first
- Files `keep` names stay
- Settings written while playing, such as `d2gl.ini`, stay
- Without the button, run **Settings › Reset Game Folder** once and install the tweaks again
- **Play** installs D2GL again while `-3dfx` needs it

### Versions

A tweak installs a tested version. Set another in **Settings › Configuration**, one line per tweak, then install the tweak again:

| Tweak | Line | Versions |
| --- | --- | --- |
| cnc-ddraw | `tweak_env=CNC_DDRAW_VERSION=v7.1.0.0` | [Releases](https://github.com/FunkyFr3sh/cnc-ddraw/releases) |
| D2GL | `tweak_env=D2GL_VERSION=v1.3.3` | [Releases](https://github.com/bayaraa/d2gl/releases) |
| D2MXLUtils | `tweak_env=D2MXLUTILS_VERSION=v1.27.8` | [Releases](https://github.com/synonymouse/D2MXLUtils/releases) |
| D2Stats | `tweak_env=D2STATS_VERSION=5.1.1` | [Releases](https://github.com/azadix/D2Stats/releases) |
| QOL Mod Pack | `tweak_env=QOL_COMMIT=<full hash>` | [Commits](https://github.com/whipowill/d2-plugy-qol/commits/master) |

### Custom Tweaks

A custom tweak is `~/.d2launcher/tweaks/<id>.sh`. It replaces a tweak of the same ID. Comments before its first code describe it. Every key is required, `none` stands for no value:

```sh
#!/usr/bin/env bash
# @name Tool
# @description Installs Tool.
# @game median-xl
# @wrapper tool/tool.sh
# @options -ns
# @conflicts d2stats
# @settings tool/settings.exe
```

| Key | Holds |
| --- | --- |
| `@name` | Name the menu and the messages show |
| `@description` | What it does, in one sentence |
| `@game` | `median-xl`, `diablo2` or `all` |
| `@wrapper` | Program that starts the game, by its path in the game folder |
| `@options` | Options of Diablo II it needs |
| `@conflicts` | ID of a tweak that does not start together with it. One per line. One of the two is enough |
| `@settings` | Windows program that **Settings** in the tweak opens, by its path in the game folder |

The program of `@wrapper` gets the command of the game as its arguments and runs it. The tweak itself runs in a folder of its own, with these variables:

| Variable | Holds |
| --- | --- |
| `D2_DIR` | The game folder |
| `D2_CACHE` | A folder for downloads that stays between runs |
| `WINE` | Wine that runs the game |
| `WINEPREFIX` | Wine prefix of the game |

A line `tweak_env=NAME=value` in the configuration adds another. What the tweak prints to standard output shows after **Install**, each line a paragraph:

| Line | Shows |
| --- | --- |
| `Label: text` | The text under its label |
| `! Label: text` | The same, marked as a step by hand |
| Four spaces, then a command | The command under the line before |

A failure shows the step by hand, without one the end of all it printed.

### Fixes

Fixed files replace those of a tweak, such as for a fix no release contains yet. **Install** and **Reinstall** put them in after the script. D2Launcher brings one:

| Tweak | Version | Fixes |
| --- | --- | --- |
| D2Stats | 5.1.1 | Notifications that stay on the screen, [pull request 37](https://github.com/azadix/D2Stats/pull/37) |

Set `tweak_fixes=false` in **Settings › Configuration** to leave out all fixes, custom ones too. **Reinstall** in a tweak then brings back its original files.

Custom ones lie in `~/.d2launcher/tweaks/fixes` and come first. `fixes.csv` there has a line per file:

```csv
tweak,version,file,original_sha256,source
d2stats,5.1.1,d2stats/d2stats_ui.dll,ed320eab8604778c35cd20a3f491df8b75f2ca17990694526a0a837363261243,https://github.com/azadix/D2Stats/pull/37/commits/d898932
```

| Column | Holds |
| --- | --- |
| `tweak` | ID of the tweak |
| `version` | Version of the tool, part of the name of the archive |
| `file` | Path in the game folder, without a comma |
| `original_sha256` | sha256 of the file the fix replaces |
| `source` | Link to the origin of the fix, optional |

- The fixed files lie beside it in `<id>-<version>.tar.gz`, such as `d2stats-5.1.1.tar.gz`, without folders. Other files in it, such as licenses, stay out of the game folder
- The sha256 decides which version fits. Without one, such as after an update of the tool, the tweak stays as installed. The log names the result
- The files of a version go in together or not at all. Several originals of a file take a line each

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
| Wine Configuration | Edits the Windows version, drives and audio of the prefix |
| Run Program | Opens an `.exe` or `.msi` file in the Wine prefix of the game, such as the installer of a mod |
| Reset Game Folder | Restores the original files and removes all tweaks, saves stay |
| Reinstall Wine | Downloads the bundled Wine again |
| Update D2Launcher | Installs the newest release, without a package manager |

How D2Launcher updates depends on its installation:

- From the AUR, the package manager updates it. **Update D2Launcher** does not show
- Unpacked from a release, it shows a notification at the start when a new one is out. **Update D2Launcher** downloads it, checks its sha256, installs it and restarts

### Configuration

`~/.d2launcher/d2launcher.conf` holds the settings. A line is `setting=value`, a line starting with `#` is a comment, and `~/` stands for the home folder. A setting left out or empty keeps its default. A mistake opens the editor again with its line. An empty file returns to the defaults.

| Setting | Default | Meaning |
| --- | --- | --- |
| `median_xl` | `true` | Median XL on top of Diablo II |
| `channel` | `public` | Median XL channel, `public` or `beta` |
| `keep` | empty | File in the game folder that Median XL updates leave untouched, such as `ddraw.ini`. One per line |
| `game_env` | empty | Environment variable for the game, such as `PULSE_LATENCY_MSEC=120`. One per line |
| `game_wrapper` | empty | Program that starts the game, with its arguments, such as `gamemoderun`. One per line |
| `game_options` | empty | More options for Diablo II, such as `-ns` |
| `wine` | empty, the bundled Wine | Wine that runs the game, such as `/usr/bin/wine` |
| `wine_version` | empty, the tested release | Release of [Kron4ek's Wine-Builds](https://github.com/Kron4ek/Wine-Builds/releases) for the bundled Wine, such as `11.23` |
| `prefix` | `~/.d2launcher/wineprefix` | Wine prefix of the game, an absolute path |
| `tweak_fixes` | `true` | [Fixes](#fixes) on top of the tweaks |
| `tweak_env` | empty, the tested versions | Another version of a tweak, such as `tweak_env=D2GL_VERSION=v1.3.3`. One per line, [all tweaks](#versions) |

### Game Command

The renderer needs no entry: **Play** starts with `-3dfx` for D2GL, or with the one of an enabled tweak, such as `-ddraw` of cnc-ddraw. `game_env` sets variables for the game, `game_wrapper` stands in front of it and `game_options` adds more options:

| Line | Starts |
| --- | --- |
| `game_options=-fullscreen false` | Median XL in a window |
| `game_options=-ddraw` | D2GL over DirectDraw |
| `game_options=-skiptobnet` | At the Median XL login |
| `game_options=-ns` | Without sound |
| `game_wrapper=gamemoderun` | With GameMode |
| `game_wrapper=prime-run` | On the NVIDIA card of a laptop |
| `game_wrapper=gamescope -w 1920 -h 1080 -f --` | In gamescope |
| `game_env=PULSE_LATENCY_MSEC=120` | Without crackling sound |
| `game_env=WINEDEBUG=warn+all` | With more of Wine in the log |

**Note:** _No shell runs `game_wrapper` and `game_options`. They split at spaces, and D2Launcher refuses quotes and ``; & | < > $ ` \ ( ) { }``. `game_env` takes its value as written. The program of `game_wrapper` has to be installed._

## Wine

The bundled Wine is Proton in the WoW64 build of [Kron4ek](https://github.com/Kron4ek/Wine-Builds). It needs x86_64 and glibc. On other systems, such as NixOS or Alpine Linux, set `wine` to another Wine. `wine_version` names another release of Kron4ek. D2Launcher checks the tested one against its sha256 and its version, another against the sha256 its release lists. Another Wine backs up the saves at its first use, then updates the prefix and takes the saves along.

D2Launcher keeps Wine apart from the system:

- Wine variables of the shell, such as `WINEDLLOVERRIDES`, stay away from the game. Set the ones it needs in `game_env`, the prefix in `prefix`
- `WINEDLLOVERRIDES` in `game_env` replaces the one of D2Launcher and needs `ddraw=n,b` for `-ddraw`
- Windows programs get no menu entries or file types in the desktop

## Reset

- The store holds Diablo II as copied. A missing game folder comes back from there on **Restore**
- **Settings › Reset Game Folder** rebuilds the game folder from the store, with the installed Median XL when it is on. Saves and the files named in `keep` stay unchanged. All other changed and added files, such as tweak settings, go to the backup
- Install the tweaks again after a reset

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
| `~/.d2launcher/tweaks` | Custom tweaks and fixes |
| `~/.d2launcher/wineprefix` | The Wine prefix with the saves |
| `~/.d2launcher/backup` | The saves before an import or a new Wine, and the files Replace, Reset, Uninstall or a switch of `median_xl` set aside, each under its date |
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
