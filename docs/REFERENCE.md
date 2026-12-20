# Reference

**?** in a menu opens this page at the section of the menu.

| Menu | Does |
| --- | --- |
| Play | Starts the game with the enabled tweaks, after setting up what is missing |
| [Median XL](#median-xl) | Updates Median XL or installs another version |
| [Tweaks](#tweaks) | Installs, configures and uninstalls additions to the game |
| [Saves](#saves) | Restores, exports and imports the saves |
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

## Language and Font

Median XL loads a translation and another font from the game folder `~/.d2launcher/diablo2`:

| File | Takes effect |
| --- | --- |
| `lang-<code>.mpq` | With its code in `game_options`, such as `game_options=-lang ru` for `lang-ru.mpq` |
| `font.mpq` | At the next start |

- Translations are in the [forum](https://forum.median-xl.com/viewtopic.php?t=22977), fonts among the [tools](https://www.median-xl.com/tools.php) of Median XL
- Name the file in `keep`, so a reset of the game folder leaves it there

**Note:** _Some fonts crash the game when it shows certain items. Delete `font.mpq` in this case._

## Diablo II Alone

Set `median_xl=false` in **Settings › Configuration** to play without Median XL, `median_xl=true` to return to it. The next **Play** rebuilds the game folder from the store, offline too.

- Saves and files that `keep` names stay, other changed files go into the backup, those of tweaks too
- Install the tweaks again after a switch
- The Median XL menu is hidden

## Tweaks

A tweak is a script that changes the game folder. The menu names its game, and one for the other game than `median_xl` chooses does not run. **Ok** shows what a tweak does. **Install** and **Reinstall** show its script first, then run it. An installed tweak starts with the game. An update of D2Launcher leaves it as it is. Where its script or its [fixes](#fixes) changed, the menu shows **update available**, then **Reinstall** installs the new one and leaves a disabled tweak disabled. D2Launcher brings seven:

| Tweak | Installs | Settings |
| --- | --- | --- |
| cnc-ddraw | DirectDraw renderer for `-ddraw` | **Tweaks › cnc-ddraw › Settings**, `ddraw.ini` |
| D2GL | OpenGL renderer for `-3dfx`, for Diablo II alone | Ctrl+O in the game, `d2gl.ini` |
| D2MXLUtils | Drop notifier for Median XL | Its own window, which also updates it |
| D2Stats | Character stats and drop notifier for Median XL | Its own window, `D2Stats.exe.ini` |
| Offline Tools | Editor for offline characters, items and stashes of Median XL | **Tweaks › Offline Tools › Open** starts it |
| PlugY | PlugY with a shared stash, for Diablo II alone | `PlugY.ini` |
| QOL Mod Pack | Will Scarlet's QOL Mod Pack with PlugY and D2GL, for Diablo II 1.13d alone | `qol.ini`, `PlugY.ini` |

### Installation

- PlugY opens its patcher, and **Yes** installs it
- cnc-ddraw starts in borderless fullscreen and keeps the aspect ratio. Alt+Enter in the game puts it in a window. In exclusive fullscreen, the picture can stay black after a change of windows
- D2Stats needs a Vulkan driver. A reinstall keeps its settings, notifier rules and sounds
- D2Stats lifts the memory protection of the running game, which it needs under Wine. Use it online at your own risk
- Offline Tools do not start with the game. They back up each save they change beside it, as a `.bak` file with the date
- D2MXLUtils needs permission to read the memory of the game. Without it, the tweak does not install and the game starts alone
- On GNOME, the panels of D2MXLUtils need a [fix](#fixes) and Python to take keys and clicks, such as the item search with Alt+F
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
- cnc-ddraw and D2GL install again by themselves when another tweak overwrote their files, such as the QOL Mod Pack. Their settings stay
- PlugY is part of the game files and always starts
- The game and the windows of its tweaks, such as D2Stats, are one app with the icon of D2Launcher. Switch between them as between the windows of an app, on GNOME with Alt and the key above Tab. A Wine other than Proton and programs such as gamescope show their own icon

### D2GL

**Play** installs the tweak D2GL by itself when `-3dfx` finds no `glide3x.dll`, offline once it is downloaded. The D2GL of Median XL and the one of the tweak start with these settings:

- Fullscreen. Alt+Enter in the game puts it in a window. Start in a window with `game_options=-fullscreen false`, for Diablo II alone with `fullscreen=false` in `d2gl.ini`
- Sharp upscaling, Sharpen and FXAA
- HD cursor and Motion Prediction
- No intro

For Diablo II alone, disable the tweak D2GL to choose another renderer in `game_options`, such as `-ddraw`.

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
- Files written later outside the folders of the tweak stay
- Without the button, run **Settings › Reset Game Folder** once and install the tweaks again
- **Play** installs D2GL again while `-3dfx` needs it

### Versions

A tweak installs a tested version, which its script names under `@env`. Set another in **Settings › Configuration**, such as `tweak_env=D2GL_VERSION=v1.3.2`, one line per variable, then install the tweak again:

| Tweak | Variable | Versions |
| --- | --- | --- |
| cnc-ddraw | `CNC_DDRAW_VERSION` | [Releases](https://github.com/FunkyFr3sh/cnc-ddraw/releases) |
| D2GL | `D2GL_VERSION` | [Releases](https://github.com/bayaraa/d2gl/releases) |
| D2MXLUtils | `D2MXLUTILS_VERSION` | [Releases](https://github.com/synonymouse/D2MXLUtils/releases) |
| D2Stats | `D2STATS_VERSION` | [Releases](https://github.com/azadix/D2Stats/releases) |
| Offline Tools | `OFFLINE_TOOLS_VERSION` | [Releases](https://github.com/kambala-decapitator/MedianXLOfflineTools/releases) from 0.6.6 |
| Offline Tools, game data | `OFFLINE_TOOLS_DATA` | `sigma-<version>.zip` of the release above |
| QOL Mod Pack | `QOL_COMMIT` | Full hash of a [commit](https://github.com/whipowill/d2-plugy-qol/commits/master) |

D2Launcher checks each download of the tested version against its sha256. Another version has none, and a message says so.

### Custom Tweaks

A custom tweak is `~/.d2launcher/tweaks/<id>.sh`. It replaces a tweak of the same ID. Comments at its start describe it, one `# @key value` per line, in any order. Each key is optional and stands once, unless it says one per line. A tweak with an unknown key or an invalid value cannot be installed, its page names the line:

| Key | Example | Holds |
| --- | --- | --- |
| `@name` | `Tool` | Name the menu and the messages show, the ID by default |
| `@description` | `Shows item drops.` | What it does, in one sentence |
| `@game` | `median-xl` | `median-xl`, `diablo2` or `all`, the default |
| `@conflicts` | `d2stats` | ID of a tweak that does not start together with it. One per line. One of the two is enough |
| `@provides` | `glide3x.dll` | File it brings. One per line. **Play** installs the tweak when `-3dfx` finds no `glide3x.dll`, a custom one first |
| `@wrapper` | `tool/tool.sh` | Program that starts the game, `<id>.sh` for the tweak itself |
| `@options` | `-direct -txt` | Options of Diablo II it needs, with their values |
| `@open` | `tool/tool.exe` | Windows program the button **Open** starts |
| `@settings` | `tool/config.exe` | Windows program the button **Settings** starts |
| `@env` | `TOOL_VERSION=1.2` | Variable for the tweak with its default, such as the tested version. One per line |
| `@download` | `tool.zip <sha256> https://example.org/$TOOL_VERSION/tool.zip` | File for the tweak: its name, its sha256 and its URL, with variables of `@env` as `$NAME`. One per line |

Programs are named by their path in the game folder, one directly in it as `./tool.sh`. The program of `@wrapper` gets the command of the game as its arguments and runs it in the game folder. A tweak that names itself there gets arguments only at the start of the game. The tweak itself runs in a folder of its own, which holds the files of `@download`, with these variables:

| Variable | Holds |
| --- | --- |
| `D2_DIR` | The game folder |
| `D2_CACHE` | A folder for downloads that stays between runs |
| `D2_VERSION` | The version of Diablo II, such as `1.13d`, empty for an unknown one |
| `WINE` | Wine that runs the game |
| `WINEPREFIX` | Wine prefix of the game |

The cache keeps the files of `@download`. D2Launcher checks the ones of the version under `@env` against their sha256 each time. A URL over `http` takes no variable.

Write the sha256 of each `@download` into a tweak, also in place of a placeholder such as `x`:

```sh
d2launcher --checksums ~/.d2launcher/tweaks/tool.sh
```

A line `tweak_env=NAME=value` in the configuration replaces a variable of `@env` or adds another. What the tweak prints to standard output shows after **Install**, each line a paragraph:

| Line | Shows |
| --- | --- |
| `Label: text` | The text under its label |
| `! Label: text` | The same, marked as a step by hand |
| Four spaces, then a command | The command under the line before |

A failure shows the step by hand, without one the end of all it printed.

### Fixes

Fixes repair faults of a tool or the desktop, such as until a release contains the fix. They replace files of a tweak or add some. **Install** and **Reinstall** put them in after the script. D2Launcher brings three:

| Tweak | Version | Fixes |
| --- | --- | --- |
| D2Stats | 5.1.1 | Notifications that stay on the screen, [pull request 37](https://github.com/azadix/D2Stats/pull/37) |
| D2Stats | 5.1.1 | Focus and mouse that D2Stats takes from the game, [Wine bug 61045](https://bugs.winehq.org/show_bug.cgi?id=61045) |
| D2MXLUtils | All | Panels that take no keys and clicks on GNOME, [pull request 26](https://github.com/synonymouse/D2MXLUtils/pull/26) |

Set `tweak_fixes=false` in **Settings › Configuration** to leave out all fixes, custom ones too. **Reinstall** in a tweak then brings back its original files.

Custom ones lie in `~/.d2launcher/tweaks/fixes` and come first. `fixes.csv` there has a line per file:

```csv
tweak,version,file,original_sha256,source
d2stats,5.1.1,d2stats/d2stats_ui.dll,ed320eab8604778c35cd20a3f491df8b75f2ca17990694526a0a837363261243,https://github.com/azadix/D2Stats/pull/37/commits/d898932
```

| Column | Holds |
| --- | --- |
| `tweak` | ID of the tweak |
| `version` | Version of the tool, part of the name of the folder or archive |
| `file` | Path in the game folder, without a comma |
| `original_sha256` | sha256 of the file the fix replaces, empty for a file the tool lacks |
| `source` | Link to the origin of the fix, optional |

- The fixed files lie beside it in the folder `<id>-<version>`, such as `d2stats-5.1.1`, or packed in `<id>-<version>.tar.gz`, both without folders inside. Both work the same, the folder comes first. Other files in it, such as licenses, stay out of the game folder
- The sha256 decides which version fits. Where none fits, such as after an update of the tool, the tweak stays as installed. The log names the result
- The files of a version go in together or not at all. Several originals of a file take a line each

## Saves

The saves of Median XL and Diablo II lie apart:

| Game | Saves |
| --- | --- |
| Median XL | `drive_c/users/<user>/AppData/Roaming/MedianXL` in the prefix |
| Diablo II | `drive_c/users/<user>/Saved Games/Diablo II` in the prefix |
| Diablo II before 1.14 | `save` in the game folder |

- **Play** backs up the saves before the game, every ten minutes while it runs and after its end, each time only when they changed
- **Saves** lists the backups with version, characters and levels. A damaged character is one the game cannot read, such as an empty file after a crash
- The 20 newest backups of each game stay, and the last one of each of the 30 last days with a backup. **Protect** keeps a backup until **Unprotect**
- **Restore** brings back all saves of a backup. Those of the same name are replaced, the others stay. The current saves are backed up first
- **Export** packs the saves into a zip named by game, version and date. It shows once there are saves
- **Import** unpacks one the way Restore does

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
| `keep` | empty | File in the game folder that Median XL updates leave untouched, such as `font.mpq`. One per line |
| `game_env` | empty | Environment variable for the game, such as `PULSE_LATENCY_MSEC=120`. One per line |
| `game_wrapper` | empty | Program that starts the game, with its arguments, such as `gamemoderun`. One per line |
| `game_options` | empty | Extra options for Diablo II, such as `-ns` to turn off the sound |
| `wine` | empty, the bundled Wine | Wine that runs the game, such as `/usr/bin/wine` |
| `wine_version` | empty, the tested release | Release of [Kron4ek's Wine-Builds](https://github.com/Kron4ek/Wine-Builds/releases) for the bundled Wine, such as `11.23` |
| `prefix` | `~/.d2launcher/wineprefix` | Wine prefix of the game, an absolute path outside `wine`, `diablo2` and `store` in `~/.d2launcher` |
| `tweak_fixes` | `true` | [Fixes](#fixes) on top of the tweaks |
| `tweak_env` | empty, the tested versions | Another version of a tweak, such as `tweak_env=D2GL_VERSION=v1.3.2`. One per line, [all tweaks](#versions) |

### Game Command

**Play** sets the graphics option automatically, `-3dfx` or `-ddraw`, to match the enabled tweaks. `game_env` sets variables for the game, `game_wrapper` stands in front of it and `game_options` adds extra options:

| Line | Starts |
| --- | --- |
| `game_options=-fullscreen false` | Median XL in a window |
| `game_options=-ddraw` | D2GL over DirectDraw |
| `game_options=-skiptobnet` | At the Median XL login |
| `game_options=-ns` | Without sound |
| `game_options=-lang ru` | In Russian, with its [translation](#language-and-font) |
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
2026-10-21 11:15:09  launcher  Starting gamemoderun /home/player/.d2launcher/wine/bin/wine Game.exe -3dfx
2026-10-21 11:15:10  game      0130:err:ole:CoMarshalInterface Failed to marshal the interface
```

Wine leaves out its fixme lines.

## Files

| Path | Holds |
| --- | --- |
| `~/.d2launcher/d2launcher.conf` | The settings |
| `~/.d2launcher/logs` | The logs of the last five starts |
| `~/.d2launcher/diablo2` | The game, with Median XL as `median_xl` sets it |
| `~/.d2launcher/diablo2/d2launcher` | The files of Diablo II and Median XL with their sha1, and the version of Median XL |
| `~/.d2launcher/diablo2/d2launcher/installed-tweaks` | The installed tweaks, each with a list of the files it changed. A disabled one ends in `.disabled` |
| `~/.d2launcher/wine` | The bundled Wine |
| `~/.d2launcher/store` | Diablo II and the stored Median XL versions, each file once |
| `~/.d2launcher/tweaks` | Custom tweaks and fixes |
| `~/.d2launcher/wineprefix` | The Wine prefix with the saves |
| `~/.d2launcher/backup/saves` | The backups of the saves |
| `~/.d2launcher/backup` | The files Replace, Reset, Uninstall or a switch of `median_xl` set aside, each under its date |
| `~/.cache/d2launcher` | The downloads of the tweaks |
| `~/.local/share/applications/d2launcher.local.desktop` | The menu entry of a copy unpacked by hand |

## Steam Deck

- Add **Diablo II** in Steam under **Add a Non-Steam Game** for Game Mode. It runs without a compatibility tool
- A Diablo II folder on the microSD card shows up under `/run/media` when choosing the folder

## Troubleshooting

| Problem | Solution |
| --- | --- |
| Diablo II asks for its disc | Copy every `.mpq` of the discs into `~/.d2launcher/diablo2` and name each in `keep` |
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
