# Reference

**?** in a menu opens the matching section of this page.

| Menu | Does |
| --- | --- |
| Play | Sets up what is missing, then starts the game with the enabled tweaks |
| [Median XL](#median-xl) | Updates Median XL or installs another version |
| [Tweaks](#tweaks) | Installs, configures and removes add-ons for the game |
| [Saves](#saves) | Restores, exports and imports saves |
| [Settings](#settings) | Configures the game, Wine and D2Launcher |

Two terms appear throughout:

- **Store**: copies of Diablo II and Median XL that D2Launcher keeps to rebuild the game folder
- **Prefix**: the Wine folder with the Windows environment, drive `C:` is `drive_c`

## Median XL

**Play** first checks the Median XL server for a new version. **Update** installs it, **Play &lt;version&gt;** starts the installed one. Without a connection, or if the download fails, the installed version starts. The first start installs the newest version without asking.

- An update downloads only changed files and checks each against the sha1 from the server
- If an update touches a file that was changed since the last update, by a tweak or by hand, it lists the file. **Keep Mine** keeps it, **Replace** backs it up and replaces it
- Files listed in `keep` are never listed, replaced or removed. Only a missing one is restored
- **Median XL** lists the stored versions. **Install** installs the selected one, also the installed one again. After a switch, it offers the newest save backup of that version, as an update may change the saves
- **Check for Updates** checks the server at any time. Without a stored version, **Install** does the same
- The store keeps the three newest versions of each channel plus the installed one

## Language and Font

Median XL loads a translation and a custom font from the game folder `~/.d2launcher/diablo2`:

| File | Active |
| --- | --- |
| `lang-<code>.mpq` | With the code in `game_options`, such as `game_options=-lang ru` for `lang-ru.mpq` |
| `font.mpq` | From the next start |

- Get translations in the [forum](https://forum.median-xl.com/viewtopic.php?t=22977) and fonts among the [tools](https://www.median-xl.com/tools.php) of Median XL
- Add the file to `keep`, so a reset of the game folder keeps it

**Note:** _Some fonts crash the game on certain items. Delete `font.mpq` in that case._

## Diablo II Alone

Set `median_xl=false` in **Settings › Configuration** to play without Median XL, and `median_xl=true` to go back. The next **Play** rebuilds the game folder from the store, also offline.

- Saves and files listed in `keep` stay. Other changed files, also those of tweaks, go to the backup
- Install the tweaks again after switching
- The Median XL menu is hidden

## Tweaks

A tweak is a script that changes the game folder. The menu shows the game each tweak is for. A tweak for the other game does not run. **Ok** shows what a tweak does. **Install** and **Reinstall** show the script first, then run it. An installed tweak starts with the game.

An update of D2Launcher leaves installed tweaks unchanged. If a tweak's script or files changed, the menu shows **update available**. **Reinstall** then installs the new version, and a disabled tweak stays disabled. D2Launcher comes with seven tweaks:

| Tweak | Installs | Settings |
| --- | --- | --- |
| cnc-ddraw | DirectDraw renderer for `-ddraw` | **Tweaks › cnc-ddraw › Open**, `ddraw.ini` |
| D2GL | OpenGL renderer for `-3dfx`, Diablo II only | Ctrl+O in the game, `d2gl.ini` |
| D2MXLUtils | Character stats, loot filter and drop notifications for Median XL | **Tweaks › D2MXLUtils › Open**, its window, which also updates it |
| D2Stats | Character stats and drop notifications for Median XL | **Tweaks › D2Stats › Open**, its window, `D2Stats.exe.ini` |
| Offline Tools | Editor for offline characters, items and stashes of Median XL | **Tweaks › Offline Tools › Open** |
| PlugY | PlugY with a shared stash, Diablo II only | `PlugY.ini` |
| QOL Mod Pack | Will Scarlet's QOL Mod Pack with PlugY and D2GL, Diablo II 1.13d only | `qol.ini`, `PlugY.ini` |

### Installation

- PlugY opens its patcher. **Yes** installs it
- cnc-ddraw starts in borderless fullscreen and keeps the aspect ratio. Alt+Enter switches to a window. In exclusive fullscreen, the picture may stay black after switching windows
- D2Stats needs a Vulkan driver. A reinstall keeps its settings, notifier rules and sounds
- D2Stats removes the memory protection of the running game, which it needs under Wine. Use it online at your own risk
- Offline Tools do not start with the game. They back up each save they change as a dated `.bak` file next to it
- D2MXLUtils needs permission to read the game's memory. Without it, the tweak does not install and the game starts without it
- On GNOME, the D2MXLUtils panels need Python for keys and clicks, such as the item search with Alt+F
- **Settings › Reset Game Folder** removes all tweaks

Most distributions only let a program read the memory of programs it started. D2MXLUtils needs this limit turned off. Turn it off for all programs of the user until the next reboot:

```sh
sudo sysctl kernel.yama.ptrace_scope=0
```

Or turn it off permanently, from the next boot:

```sh
echo 'kernel.yama.ptrace_scope=0' | sudo tee /etc/sysctl.d/99-d2mxlutils.conf
```

**Note:** _With the limit off, every program of the user can read the memory of the others, such as a browser or a password manager. Delete the file to turn the limit back on at the next boot._

### Game Start

**Play** starts the game with the programs and options of the enabled tweaks.

- Each option is set once. An option of a tweak replaces the same one in `game_options` and the default, such as `-ddraw` of cnc-ddraw replaces `-3dfx`
- **Disable** stops a tweak from starting with the game and keeps its files. **Enable** turns it back on
- Enabling a tweak disables the tweaks it conflicts with, such as cnc-ddraw and D2GL, or D2Stats and D2MXLUtils
- If another tweak overwrote the files of cnc-ddraw or D2GL, such as the QOL Mod Pack, they install again automatically. Their settings stay
- PlugY is part of the game files and always starts
- The game and its tool windows, such as D2Stats, appear as one app with the D2Launcher icon. Switch between them like between windows of one app, on GNOME with Alt and the key above Tab. Wine builds other than Proton and programs such as gamescope show their own icon

### D2GL

**Play** installs the D2GL tweak automatically when `-3dfx` finds no `glide3x.dll`, also offline once it is downloaded. Both the D2GL of Median XL and the tweak start with these settings:

- Fullscreen. Alt+Enter switches to a window. To start in a window, set `game_options=-fullscreen false`, for Diablo II only `fullscreen=false` in `d2gl.ini`
- Sharp upscaling, Sharpen and FXAA
- HD cursor and Motion Prediction
- No intro

For Diablo II only, disable the D2GL tweak to choose another renderer in `game_options`, such as `-ddraw`.

### Widescreen

The picture keeps its aspect ratio, with black bars at the sides for 4:3. To stretch it to the full screen:

- cnc-ddraw: turn off **Maintain aspect ratio** in **Tweaks › cnc-ddraw › Open**
- D2GL: press Ctrl+O in the game and turn on **Horizontal** under **Graphics › Stretched Viewport**
- D2GL of Median XL: set `stretched_viewport=true` in `d2gl.ini`, or turn it on in the Median XL graphics settings in the game

The QOL Mod Pack already uses a widescreen resolution. The other tweaks do not change the picture.

### Uninstallation

**Uninstall** moves the files of a tweak to the backup and restores the Diablo II and Median XL files it replaced.

- Installed tweaks that share files with it are installed again. Their files are backed up first
- Files listed in `keep` stay
- Files written later outside the tweak's folders stay
- If the button is missing, run **Settings › Reset Game Folder** and install the tweaks again
- **Play** installs D2GL again as long as `-3dfx` needs it

### Versions

A tweak installs a tested version, set in its script under `@env`. To use another one, add a line such as `tweak_env=D2GL_VERSION=v1.3.2` in **Settings › Configuration**, one line per variable, then reinstall the tweak:

| Tweak | Variable | Versions |
| --- | --- | --- |
| cnc-ddraw | `CNC_DDRAW_VERSION` | [Releases](https://github.com/FunkyFr3sh/cnc-ddraw/releases) |
| D2GL | `D2GL_VERSION` | [Releases](https://github.com/bayaraa/d2gl/releases) |
| D2MXLUtils | `D2MXLUTILS_VERSION` | [Releases](https://github.com/synonymouse/D2MXLUtils/releases) |
| D2Stats | `D2STATS_VERSION` | [Releases](https://github.com/azadix/D2Stats/releases) |
| Offline Tools | `OFFLINE_TOOLS_VERSION` | [Releases](https://github.com/kambala-decapitator/MedianXLOfflineTools/releases) from 0.6.6 |
| Offline Tools, game data | `OFFLINE_TOOLS_DATA` | `sigma-<version>.zip` of the release above |
| QOL Mod Pack | `QOL_COMMIT` | Full hash of a [commit](https://github.com/whipowill/d2-plugy-qol/commits/master) |

D2Launcher checks each download of a tested version against its sha256. Other versions have no checksum, and a message says so. They install like the tested one, with the same files from D2Launcher, but may not work.

### Custom Tweaks

A custom tweak is a script `~/.d2launcher/tweaks/<id>.sh`, with its files in a folder `<id>` next to it. It replaces the built-in tweak with the same ID, including its files and updates, until it is deleted. To change a built-in tweak, copy its script and folder there. The tweak page shows the script path.

Comments at the top of the script describe the tweak, one `# @key value` per line, in any order. Every key is optional and appears once, unless marked as one per line. A tweak with an unknown key or an invalid value cannot be installed, and its page shows the line:

| Key | Example | Holds |
| --- | --- | --- |
| `@name` | `Tool` | Name in the menu and messages, the ID by default |
| `@description` | `Shows item drops.` | What the tweak does, in one sentence |
| `@game` | `median-xl` | `median-xl`, `diablo2` or `all`, the default |
| `@conflicts` | `d2stats` | ID of a tweak that cannot run at the same time. One per line, in one of the two tweaks |
| `@wrapper` | `tool/tool.sh` | Program that starts the game, `self` for the tweak script |
| `@options` | `-direct -txt` | Diablo II options the tweak needs, with values |
| `@open` | `tool/tool.exe` | Program for the **Open** button, `self` for the tweak script |
| `@env` | `TOOL_VERSION=1.2` | Variable with its default, such as the tested version. One per line |
| `@download` | `tool.zip <sha256> https://example.org/$TOOL_VERSION/tool.zip` | File name, sha256 and URL of a download, `@env` variables as `$NAME`. One per line |

Two tweaks with a renderer under `@options`, such as `-3dfx` and `-ddraw`, cannot run at the same time. If `-3dfx` finds no `glide3x.dll`, **Play** installs the tweak with `-3dfx` under `@options`, a custom one first.

Paths of programs are relative to the game folder, a file directly in it is written as `./tool.sh`. How they run:

- `@wrapper` runs in the game folder and gets the game command as arguments. With `self`, the tweak script gets arguments only at game start
- A Windows program of `@open` runs in its own folder
- Any other program of `@open` runs in the game folder, with `open` as argument and the variables `WINE` and `WINEPREFIX`

To install, the script runs in its own folder with a copy of the files in `<id>` and of the `@download` files, and with these variables:

| Variable | Holds |
| --- | --- |
| `D2_DIR` | The game folder |
| `D2_CACHE` | A download folder that persists between runs |
| `D2_VERSION` | The Diablo II version, such as `1.13d`, empty if unknown |
| `WINE` | The Wine that runs the game |
| `WINEPREFIX` | The Wine prefix of the game |

The cache keeps the `@download` files. D2Launcher checks the files of the `@env` version against their sha256 every time. A URL with `http` cannot use variables.

Write the sha256 of each `@download` into a tweak, also over a placeholder such as `x`:

```sh
d2launcher --checksums ~/.d2launcher/tweaks/tool.sh
```

A line `tweak_env=NAME=value` in the configuration overrides an `@env` variable or adds a new one. After **Install**, D2Launcher shows what the tweak printed to standard output, one paragraph per line:

| Line | Shows |
| --- | --- |
| `Label: text` | The text under the label |
| `! Label: text` | The same, marked as a manual step |
| Four spaces, then a command | The command below the previous line |

If the tweak fails, D2Launcher shows its manual steps, or the end of its output if there are none.

## Saves

Median XL and Diablo II keep their saves in different places:

| Game | Saves |
| --- | --- |
| Median XL | `drive_c/users/<user>/AppData/Roaming/MedianXL` in the prefix |
| Diablo II | `drive_c/users/<user>/Saved Games/Diablo II` in the prefix |
| Diablo II before 1.14 | `save` in the game folder |

- **Play** backs up changed saves before the game, every ten minutes while it runs, and after it ends
- **Saves** lists the backups with version, characters and levels. A damaged character is one the game cannot read, such as an empty file after a crash
- Kept are the 20 newest backups of each game, the last backup of each of the last 30 days with one, and the newest backup of each stored Median XL version. **Protect** keeps a backup until **Unprotect**
- **Restore** brings back all saves of a backup. Saves with the same name are replaced, others stay. The current saves are backed up first
- **Export** packs the saves into a zip named by game, version and date. It appears once saves exist
- **Import** unpacks such a zip like **Restore**

## Settings

Entries appear only where they apply.

| Entry | Does |
| --- | --- |
| Configuration | Edits `~/.d2launcher/d2launcher.conf` |
| Wine Configuration | Edits Windows version, drives and audio of the prefix |
| Run Program | Opens an `.exe` or `.msi` file in the game's Wine prefix, such as a mod installer |
| Reset Game Folder | Restores the original files and removes all tweaks, keeps the saves |
| Reinstall Wine | Downloads the bundled Wine again |
| Update D2Launcher | Installs the newest release, without a package manager |

How D2Launcher updates depends on how it was installed:

- From the AUR, the package manager updates it. **Update D2Launcher** is hidden
- From a release unpacked by hand, a notification at startup announces a new release. **Update D2Launcher** downloads it, checks its sha256, installs it and restarts

### Configuration

`~/.d2launcher/d2launcher.conf` holds the settings. Each line is `setting=value`, lines starting with `#` are comments, and `~/` is the home folder. A missing or empty setting uses its default. After a mistake, the editor opens again at its line. An empty file restores the defaults.

| Setting | Default | Meaning |
| --- | --- | --- |
| `median_xl` | `true` | Median XL on top of Diablo II |
| `channel` | `public` | Median XL channel, `public` or `beta` |
| `keep` | empty | File in the game folder that updates and a reset leave unchanged, such as an added `font.mpq`. One per line |
| `game_env` | empty | Environment variable for the game, such as `PULSE_LATENCY_MSEC=120`. One per line |
| `game_wrapper` | empty | Program with arguments that starts the game, such as `gamemoderun`. One per line |
| `game_options` | empty | Extra Diablo II options, such as `-ns` to turn off sound |
| `wine` | empty, the bundled Wine | Wine that runs the game, such as `/usr/bin/wine` |
| `wine_version` | empty, the tested release | Release of [Kron4ek's Wine-Builds](https://github.com/Kron4ek/Wine-Builds/releases) for the bundled Wine, such as `11.23` |
| `prefix` | `~/.d2launcher/wineprefix` | Wine prefix of the game, an absolute path outside `wine`, `diablo2` and `store` in `~/.d2launcher` |
| `tweak_env` | empty, the tested versions | Another tweak version, such as `tweak_env=D2GL_VERSION=v1.3.2`. One per line, see [all tweaks](#versions) |

### Game Command

**Play** sets the graphics option, `-3dfx` or `-ddraw`, to match the enabled tweaks. `game_env` sets variables for the game, `game_wrapper` runs before it, and `game_options` adds options:

| Line | Starts |
| --- | --- |
| `game_options=-fullscreen false` | Median XL in a window |
| `game_options=-ddraw` | D2GL over DirectDraw |
| `game_options=-skiptobnet` | At the Median XL login |
| `game_options=-ns` | Without sound |
| `game_options=-lang ru` | In Russian, with its [translation](#language-and-font) |
| `game_wrapper=gamemoderun` | With GameMode |
| `game_wrapper=prime-run` | On the NVIDIA GPU of a laptop |
| `game_wrapper=gamescope -w 1920 -h 1080 -f --` | In gamescope |
| `game_env=PULSE_LATENCY_MSEC=120` | Without crackling sound |
| `game_env=WINEDEBUG=warn+all` | With more Wine output in the log |

**Note:** _`game_wrapper` and `game_options` run without a shell. They split at spaces, and D2Launcher rejects quotes and ``; & | < > $ ` \ ( ) { }``. `game_env` takes its value as written. The `game_wrapper` program must be installed._

## Wine

The bundled Wine is Proton in the WoW64 build of [Kron4ek](https://github.com/Kron4ek/Wine-Builds). It needs x86_64 and glibc. On other systems, such as NixOS or Alpine Linux, set `wine` to another Wine. `wine_version` selects another Kron4ek release. D2Launcher checks the tested release against its sha256 and version, others against the sha256 listed in their release. When the Wine changes, D2Launcher backs up the saves, then updates the prefix and moves the saves along.

D2Launcher keeps Wine separate from the system:

- Wine variables of the shell, such as `WINEDLLOVERRIDES`, do not reach the game. Set what it needs in `game_env`, and the prefix in `prefix`
- `WINEDLLOVERRIDES` in `game_env` replaces the one of D2Launcher and needs `ddraw=n,b` for `-ddraw`
- Windows programs add no menu entries or file associations to the desktop

## Reset

- The store holds Diablo II as copied. If the game folder is missing, **Restore** brings it back from there
- **Settings › Reset Game Folder** rebuilds the game folder from the store, with the installed Median XL if it is on. Saves and files listed in `keep` stay. All other changed and added files, such as tweak settings, go to the backup
- Install the tweaks again after a reset

## Log

Each start writes `~/.d2launcher/logs/d2launcher.log` and keeps the four previous ones as `d2launcher.log.1` to `.4`. Each line has the time, the source and the message. The source is `launcher`, `wine`, `game` or `tweak`:

```
2026-10-21 11:15:09  launcher  Starting gamemoderun /home/player/.d2launcher/wine/bin/wine Game.exe -3dfx
2026-10-21 11:15:10  game      0130:err:ole:CoMarshalInterface Failed to marshal the interface
```

Wine fixme lines are left out.

## Files

| Path | Holds |
| --- | --- |
| `~/.d2launcher/d2launcher.conf` | Settings |
| `~/.d2launcher/logs` | Logs of the last five starts |
| `~/.d2launcher/diablo2` | The game, with Median XL if `median_xl` is on |
| `~/.d2launcher/diablo2/d2launcher` | Diablo II and Median XL file lists with sha1, and the Median XL version |
| `~/.d2launcher/diablo2/d2launcher/installed-tweaks` | Installed tweaks with their files and a list of changed files. Disabled ones end in `.disabled` |
| `~/.d2launcher/wine` | The bundled Wine |
| `~/.d2launcher/store` | Diablo II and the stored Median XL versions, each file once |
| `~/.d2launcher/tweaks` | Custom tweaks |
| `~/.d2launcher/wineprefix` | The Wine prefix with the saves |
| `~/.d2launcher/backup/saves` | Save backups |
| `~/.d2launcher/backup` | Files set aside by Replace, Reset, Uninstall or a `median_xl` switch, by date |
| `~/.cache/d2launcher` | Tweak downloads |
| `~/.local/share/applications/d2launcher.local.desktop` | Menu entry of a release unpacked by hand |

## Steam Deck

- For Game Mode, add **Diablo II** in Steam with **Add a Non-Steam Game**. It runs without a compatibility tool
- A Diablo II folder on the microSD card is under `/run/media` when choosing the folder

## Troubleshooting

| Problem | Solution |
| --- | --- |
| Diablo II asks for its disc | Copy every `.mpq` from the discs into `~/.d2launcher/diablo2` and add each to `keep` |
| The game shows no picture | Install the OpenGL driver of the graphics card. The log shows what Wine is missing |
| The Blizzard installer keeps **Agree** greyed out | Install Wine Gecko in the Wine that runs the installer |
| The window is cut off in COSMIC | Make it float with Super+G |
| NPCs speak another language than their text | Median XL expects an English Diablo II. Install Diablo II in English |

## Uninstall

Remove the package `d2launcher` with the package manager, or delete the unpacked folder. Game and settings stay.

> [!CAUTION]
> The next command deletes the game, settings, backups and saves. Export the saves first.

Delete all D2Launcher data:

```sh
rm -rf ~/.d2launcher ~/.cache/d2launcher ~/.local/share/applications/d2launcher.local.desktop
```
