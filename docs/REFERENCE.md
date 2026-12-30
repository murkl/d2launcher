# Reference

Terms used throughout:

- **Game folder**: the game that **Play** starts
- **Store**: copies of Diablo II and Median XL that D2Launcher keeps to rebuild the game folder
- **Prefix**: the Wine folder with the Windows environment, drive `C:` is `drive_c`

## Median XL

**Play** first checks the Median XL server for a new version. Without a connection, or if the download fails, the installed version starts. The first start installs the newest version without asking.

- An update downloads only changed files and checks each against the sha1 from the server
- If an update touches a file changed since the last update, by a tweak or by hand, D2Launcher asks whether to keep it
- Files listed in `keep` are never listed, replaced or removed. Only a missing one is restored
- After a switch to another version, D2Launcher offers the newest save backup of that version, as an update may change the saves
- The store keeps the three newest versions of each channel plus the installed one

### Language and Font

Median XL loads a translation and a custom font from the game folder:

| File | Active |
| --- | --- |
| `lang-<code>.mpq` | With the code in `game_options`, such as `game_options=-lang ru` for `lang-ru.mpq` |
| `font.mpq` | From the next start |

- Get translations in the [forum](https://forum.median-xl.com/viewtopic.php?t=22977) and fonts among the [tools](https://www.median-xl.com/tools.php) of Median XL
- Add the file to `keep`, so a reset of the game folder keeps it

**Note:** _Some fonts crash the game on certain items. Delete `font.mpq` in that case._

### Without Median XL

Set `median_xl=false` in **Settings › Configuration** to play Diablo II alone, and `median_xl=true` to go back. The next **Play** rebuilds the game folder from the store like **[➜ Reset Game Folder](#reset-game-folder)**, also offline. The Median XL menu is hidden.

## Tweaks

A tweak is a script that changes the game folder. **Reinstall** keeps a disabled tweak disabled.

### Game Start

**Play** starts the game with the programs and options of the enabled tweaks.

- Each option is set once. An option of a tweak replaces the same one in `game_options` and the default, such as `-ddraw` of cnc-ddraw replaces `-3dfx`
- Enabling a tweak disables the tweaks it conflicts with, such as cnc-ddraw and D2GL, or D2Stats and D2MXLUtils
- After an update of D2Launcher, **Play** offers to reinstall outdated tweaks that are enabled
- If another tweak overwrote the files of cnc-ddraw or D2GL, such as the QOL Mod Pack, they install again automatically. Their settings stay

### Uninstall

**Uninstall** moves the files of a tweak to the backup and restores the Diablo II and Median XL files it replaced.

- Installed tweaks that share files with it are installed again. Their files are backed up first
- Files listed in `keep` stay, as do files written later outside the tweak's folders
- If the button is missing, use **[➜ Reset Game Folder](#reset-game-folder)**

### Versions

A tweak installs a tested version, set in its script under `@env`. To use another one, add a line such as `tweak_env=D2GL_VERSION=v1.3.2` in **Settings › Configuration**, one line per variable, then reinstall the tweak:

| Tweak | Variable | Versions |
| --- | --- | --- |
| cnc-ddraw | `CNC_DDRAW_VERSION` | [Releases](https://github.com/FunkyFr3sh/cnc-ddraw/releases) |
| D2GL | `D2GL_VERSION` | [Releases](https://github.com/bayaraa/d2gl/releases) |
| D2MXLUtils | `D2MXLUTILS_VERSION` | [Releases](https://github.com/synonymouse/D2MXLUtils/releases) |
| D2Stats | `D2STATS_VERSION` | [Releases](https://github.com/azadix/D2Stats/releases) from 5.1.2 |
| Offline Tools | `OFFLINE_TOOLS_VERSION` | [Releases](https://github.com/kambala-decapitator/MedianXLOfflineTools/releases) from 0.6.6 |
| Offline Tools, game data | `OFFLINE_TOOLS_DATA` | `sigma-<version>.zip` of the release above |
| QOL Mod Pack | `QOL_COMMIT` | Full hash of a [commit](https://github.com/whipowill/d2-plugy-qol/commits/master) |

D2Launcher checks each download of a tested version against its sha256. Other versions have no checksum. They install like the tested one, with the same files from D2Launcher, but may not work.

## Built-in Tweaks

### cnc-ddraw

- Settings in **Open** and `ddraw.ini`
- Starts in borderless fullscreen and keeps the aspect ratio. Alt+Enter switches to a window
- In exclusive fullscreen, the picture may stay black after switching windows
- For widescreen, turn off **Maintain aspect ratio** in **Open**

### D2GL

- Settings with Ctrl+O in the game and in `d2gl.ini`
- Without Median XL, **Play** installs it, as `-3dfx` needs its `glide3x.dll`. Once downloaded, also offline

Both the D2GL of Median XL and the tweak start in fullscreen with sharp upscaling, Sharpen, FXAA, the HD cursor, Motion Prediction and no intro. Alt+Enter switches to a window. To change that:

| Change | Median XL | Diablo II |
| --- | --- | --- |
| Start in a window | `game_options=-fullscreen false` | `fullscreen=false` in `d2gl.ini` |
| Stretch to widescreen | `stretched_viewport=true` in `d2gl.ini`, or the graphics settings in the game | Ctrl+O, **Graphics › Stretched Viewport › Horizontal** |
| Draw over DirectDraw | `game_options=-ddraw` | Disable the tweak, then `game_options=-ddraw` |

### D2MXLUtils

- Settings in its window, which also updates the tool
- On GNOME, its panels need Python for keys and clicks, such as the item search with Alt+F
- It needs permission to read the game's memory. Without it, a dialog shows the command before the game starts. Run it before choosing **OK**, or the game starts without D2MXLUtils

Most distributions only let a program read the memory of programs it started. Turn this limit off for all programs of the user until the next reboot:

```sh
sudo sysctl kernel.yama.ptrace_scope=0
```

Or turn it off permanently, from the next boot:

```sh
echo 'kernel.yama.ptrace_scope=0' | sudo tee /etc/sysctl.d/99-d2mxlutils.conf
```

**Note:** _With the limit off, every program of the user can read the memory of the others, such as a browser or a password manager. Delete the file to turn the limit back on at the next boot._

### D2Stats

- Settings in its window and `D2Stats.exe.ini`. A reinstall keeps them, with the notifier rules and sounds
- Needs a Vulkan driver
- Removes the memory protection of the running game, which it needs under Wine. Use it online at your own risk

### Offline Tools

- No settings. Starts only with **Open**, not with the game
- Backs up each save they change as a dated `.bak` file next to it

### PlugY

- Settings in `PlugY.ini`. A reinstall keeps them
- Opens its patcher on install. **Yes** installs it
- Patches the game files, so it has no **Disable**

### QOL Mod Pack

- Settings in `qol.ini` and `PlugY.ini`. A reinstall keeps them
- Plays in widescreen

## Custom Tweaks

A custom tweak is a script `~/.d2launcher/tweaks/<id>.sh`, with its files in a folder `<id>` next to it. It replaces the built-in tweak with the same ID, including its files and updates, until it is deleted. To change a built-in tweak, copy its script and folder there.

### Keys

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

- Two tweaks with a renderer under `@options`, such as `-3dfx` and `-ddraw`, cannot run at the same time
- A custom tweak with `-3dfx` under `@options` takes precedence over D2GL
- Paths of programs are relative to the game folder, a file directly in it is written as `./tool.sh`
- `@wrapper` runs in the game folder and gets the game command as arguments. With `self`, it is the tweak script, which installs when it gets no arguments
- A Windows program of `@open` runs in its own folder. Any other runs in the game folder, with `open` as argument and the variables `WINE` and `WINEPREFIX`
- `tweak_env` in the configuration overrides an `@env` variable or adds a new one
- A URL with `http` cannot use variables

Write the sha256 of each `@download` into a tweak, also over a placeholder such as `x`:

```sh
d2launcher --checksums ~/.d2launcher/tweaks/tool.sh
```

### Install Script

To install, the script runs in its own folder with a copy of the files in `<id>` and of the `@download` files. The cache keeps the `@download` files, and D2Launcher checks those of the `@env` version against their sha256 every time. The script gets these variables:

| Variable | Holds |
| --- | --- |
| `D2_DIR` | The game folder |
| `D2_CACHE` | A download folder that persists between runs |
| `D2_VERSION` | The Diablo II version, such as `1.13d`, empty if unknown |
| `WINE` | The Wine that runs the game |
| `WINEPREFIX` | The Wine prefix of the game |

After **Install**, D2Launcher shows what the tweak printed to standard output, one paragraph per line. If the tweak fails, it shows the manual steps, or the end of the output if there are none:

| Line | Shows |
| --- | --- |
| `Label: text` | The text under the label |
| `! Label: text` | The same, marked as a manual step |
| Four spaces, then a command | The command below the previous line |

A line `! Label: text` also appears in a dialog if a `@wrapper` program prints it, after the game ends, or if an `@open` script prints it and fails within ten seconds.

## Saves

Median XL and Diablo II keep their saves in different places:

| Game | Saves |
| --- | --- |
| Median XL | `drive_c/users/<user>/AppData/Roaming/MedianXL` in the prefix |
| Diablo II | `drive_c/users/<user>/Saved Games/Diablo II` in the prefix |
| Diablo II before 1.14 | `Save` in the game folder |

- **Play** backs up changed saves before the game, every ten minutes while it runs, and after it ends
- Kept are the 20 newest backups of each game, the last backup of each of the last 30 days with one, and the newest backup of each stored Median XL version
- **Protect** keeps a backup from automatic deletion, **Unprotect** undoes it
- **(damaged)** marks a character the game cannot read, such as an empty file after a crash
- **Export** packs the saves into a zip named by game, version and date. **Import** restores such a zip

## Settings

`~/.d2launcher/d2launcher.conf` holds the settings, each with a comment. Each line is `setting=value`, lines starting with `#` are comments, and `~/` is the home folder. A missing or empty setting uses its default. After a mistake, a message names its line and the editor opens again. An empty file restores the defaults.

| Setting | Default | Holds |
| --- | --- | --- |
| `median_xl` | `true` | Median XL on top of Diablo II, `true` or `false` |
| `channel` | `public` | Median XL channel, `public` or `beta` |
| `keep` | empty | File in the game folder that updates and resets leave unchanged, one per line |
| `game_env` | empty | Environment variable for the game, as `NAME=value`, one per line |
| `game_wrapper` | empty | Program that starts the game, with its arguments, one per line |
| `game_options` | empty | Extra options for Diablo II |
| `wine` | bundled Wine | Wine that runs the game, such as `/usr/bin/wine` |
| `wine_version` | tested release | Release of [Kron4ek's Wine-Builds](https://github.com/Kron4ek/Wine-Builds/releases) for the bundled Wine |
| `prefix` | `~/.d2launcher/wineprefix` | Wine prefix of the game |
| `tweak_env` | tested versions | Version of a tweak, see **[➜ Versions](#versions)** |

- **Play** starts with `-3dfx`. A renderer in `game_options`, such as `-ddraw`, replaces it, and the one of an enabled tweak wins
- `wine` needs `wineserver` beside it
- `prefix` is an absolute path outside `wine`, `diablo2` and `store` in `~/.d2launcher`
- `game_wrapper` and `game_options` run without a shell. They split at spaces, and D2Launcher rejects quotes and ``; & | < > $ ` \ ( ) { }``. The `game_wrapper` program must be installed
- `game_env` takes its value as written

### Examples

| Line | Starts |
| --- | --- |
| `game_options=-skiptobnet` | At the Median XL login |
| `game_options=-ns` | Without sound |
| `game_wrapper=gamemoderun` | With GameMode |
| `game_wrapper=prime-run` | On the NVIDIA GPU of a laptop |
| `game_wrapper=gamescope -w 1920 -h 1080 -f --` | In gamescope |
| `game_env=PULSE_LATENCY_MSEC=120` | Without crackling sound |
| `game_env=WINEDEBUG=warn+all` | With more Wine output in the log |

### Reset Game Folder

**Reset Game Folder** rebuilds the game folder from the store, with the installed Median XL if it is on. If the game folder is missing, **Restore** brings it back from the store.

### Wine

The bundled Wine is Proton in the WoW64 build of [Kron4ek](https://github.com/Kron4ek/Wine-Builds). It needs x86_64 and glibc. On other systems, such as NixOS or Alpine Linux, set `wine` to another Wine. When the Wine changes, D2Launcher backs up the saves, then updates the prefix and moves the saves along.

- Wine variables of the shell, such as `WINEDLLOVERRIDES`, do not reach the game. Set what it needs in `game_env`, and the prefix in `prefix`
- `WINEDLLOVERRIDES` in `game_env` replaces the one of D2Launcher and needs `ddraw=n,b` for `-ddraw`
- Windows programs add no menu entries or file associations to the desktop
- The game and its tool windows, such as D2Stats, appear as one app with the D2Launcher icon. Switch between them like between windows of one app, on GNOME with Alt and the key above Tab. Wine builds other than Proton and programs such as gamescope show their own icon

### Update D2Launcher

From the AUR, the package manager updates D2Launcher. From a release unpacked by hand, a notification at startup announces a new release, and **Update D2Launcher** downloads it, checks its sha256, installs it and restarts.

## Game Launchers

Add this command to a game launcher such as Faugus Launcher to start the game without the menu:

```sh
d2launcher --play
```

It does the same as **Play**. If the game does not start, the menu opens.

## Language

D2Launcher appears in the language of the system, or in English where a translation is missing. The log and the comments in the configuration are always English.

## Log

Each start writes `~/.d2launcher/logs/d2launcher.log` and keeps the four previous ones as `d2launcher.log.1` to `.4`. Each line holds time, source (`launcher`, `wine`, `game` or `tweak`) and message:

```
2026-10-21 11:15:09  launcher  Starting gamemoderun /home/player/.d2launcher/wine/bin/wine Game.exe -3dfx
2026-10-21 11:15:10  game      0130:err:ole:CoMarshalInterface Failed to marshal the interface
```

## Files

| Path | Holds |
| --- | --- |
| `~/.d2launcher/d2launcher.conf` | Settings |
| `~/.d2launcher/logs` | Logs of the last five starts |
| `~/.d2launcher/diablo2` | The game folder, with Median XL if `median_xl` is on |
| `~/.d2launcher/diablo2/d2launcher` | Diablo II and Median XL file lists with sha1, and the Median XL version |
| `~/.d2launcher/diablo2/d2launcher/installed-tweaks` | Installed tweaks with their files and a list of changed files. Disabled ones end in `.disabled` |
| `~/.d2launcher/store` | Diablo II and the stored Median XL versions, each file once |
| `~/.d2launcher/tweaks` | Custom tweaks |
| `~/.d2launcher/wine` | The bundled Wine |
| `~/.d2launcher/wineprefix` | The Wine prefix with the saves |
| `~/.d2launcher/backup` | Files set aside by Replace, Reset, Uninstall or a `median_xl` switch, by date |
| `~/.d2launcher/backup/saves` | Save backups |
| `~/.cache/d2launcher` | Tweak downloads |
| `~/.local/share/applications/d2launcher.local.desktop` | Menu entry of a release unpacked by hand |

## Troubleshooting

| Problem | Solution |
| --- | --- |
| Diablo II asks for its disc | Copy every `.mpq` from the discs into the game folder and add each to `keep` |
| The game shows no picture | Install the OpenGL driver of the graphics card. The log shows what Wine is missing |
| The Blizzard installer keeps **Agree** greyed out | Install Wine Gecko in the Wine that runs the installer |
| The window is cut off in COSMIC | Make it float with Super+G |
| NPCs speak another language than their text | Median XL expects an English Diablo II. Install Diablo II in English |
| Diablo II is missing in the Game Mode of the Steam Deck | Add it in Steam with **Add a Non-Steam Game**, without a compatibility tool |
| The microSD card is missing when choosing the Diablo II folder | Open `/run/media` |

## Uninstall D2Launcher

Remove the package `d2launcher` with the package manager, or delete the unpacked folder and `~/.local/share/applications/d2launcher.local.desktop`. Game and settings stay.

> [!CAUTION]
> The next command deletes the game, settings, backups and saves. Export the saves first.

Delete all D2Launcher data:

```sh
rm -rf ~/.d2launcher ~/.cache/d2launcher ~/.local/share/applications/d2launcher.local.desktop
```
