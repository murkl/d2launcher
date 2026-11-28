# Reference

## Settings

**Settings › Configuration** opens `~/.d2launcher/d2launcher.conf`. A line is `setting=value` and `#` starts a comment. The first start writes each setting at its default, and so does a start or a save with a blank file. A setting left out keeps its default.

| Setting | Default | Meaning |
| --- | --- | --- |
| `launch_options` | `-3dfx` | Command line of Diablo II, as in Steam |
| `channel` | `public` | Median XL channel, `public` or `beta` |
| `wine` | empty, the bundled Wine | Wine that runs the game, such as `/usr/bin/wine` |
| `prefix` | `~/.d2launcher/wineprefix` | Wine prefix of the game |
| `median_xl` | `true` | Median XL on top of Diablo II |
| `d2stats` | `false` | D2Stats beside Median XL |
| `keep` | empty | Game folder file that Median XL updates leave untouched, such as `ddraw.ini`. One line per file |

### Launch Options

`%command%` stands for the game, as in Steam. Without it, the options are the game's arguments.

| Launch Options | Starts |
| --- | --- |
| `-3dfx` | D2GL, which Median XL brings |
| `-ddraw` | D2GL over DirectDraw, cnc-ddraw after its tweak |
| `-3dfx -w` | In a window |
| `-3dfx -skiptobnet` | At the Median XL login |
| `-3dfx -ns` | Without sound |
| `gamemoderun %command% -3dfx` | With GameMode |
| `prime-run %command% -3dfx` | On the NVIDIA card of a laptop |
| `PULSE_LATENCY_MSEC=120 %command% -3dfx` | Without crackling sound |
| `gamescope -w 1920 -h 1080 -f -- %command% -3dfx` | In gamescope |
| `WINEDEBUG=warn+all %command% -3dfx` | With more of Wine in the log |

**Note:** _No shell runs the options. They split at spaces, and D2Launcher refuses quotes and ``; & | < > $ ` \ ( ) { }``. A program in front of `%command%` has to be installed._

## Graphics

`-3dfx` starts D2GL. `-ddraw` starts the `ddraw.dll` of the game folder: D2GL from Median XL, or cnc-ddraw after its tweak. Each keeps its settings in the game folder, and updates leave them as they are.

| Renderer | Settings | File |
| --- | --- | --- |
| D2GL | Ctrl+O in the game | `d2gl.ini` |
| cnc-ddraw | **Settings › cnc-ddraw Settings** | `ddraw.ini` |

Without a `d2gl.ini`, D2Launcher starts D2GL in fullscreen with sharp upscaling (`xbr-lv2-sharp`), Sharpen, FXAA, the HD cursor and Motion Prediction, and skips the intro. The colors stay as Blizzard made them. Color grading, Bloom and the other shaders are in Ctrl+O.

## Wine

The bundled Wine is Proton 11.0-2 in the WoW64 build of Kron4ek, checked against its sha256. It runs the 32-bit game without a 32-bit library, so a Wine of the system is never needed. It needs x86_64 and glibc, so on NixOS, musl systems and ARM `wine` names another Wine. A new version of D2Launcher can bring a new Wine. The first start with it backs up the saves into `~/.d2launcher/backup`, then updates the prefix.

D2Launcher keeps Wine apart from the system:

- Wine variables of the shell, such as `WINEDLLOVERRIDES`, stay away from the game. What it should get goes into `launch_options`
- Windows programs get no menu entries or file types in the desktop
- `Game.exe` alone sees Windows 7. On a newer one, Diablo II 1.13 asks for its disc
- The prefix is `~/.d2launcher/wineprefix`, never `~/.wine`

**Settings** opens the Wine configuration and, after its tweak, the cnc-ddraw settings, runs any Windows program in the prefix, and downloads the bundled Wine again.

## Median XL

**Play** asks the Median XL server for a new version first. **Update** installs it, the other button plays the installed version. Without a connection or when the download fails, the installed version starts. The first start installs the newest version without a question.

- An update downloads only the files that changed and checks each against the sha1 the server names
- A file changed since the last update, or added by a tweak or by hand, stays, unless **Replace** is chosen when the update names it
- **Replace** backs up these files into `~/.d2launcher/backup/median-xl-<date>` first
- A file that `keep` names is never asked for, replaced or removed. Only a missing one comes back
- **Median XL › Check for Updates** asks the server at any time
- **Median XL › Choose Version** installs a stored version, the installed one too. It shows once a version is stored
- The store keeps the three newest versions and the installed one

## Diablo II Alone

With `median_xl=false`, **Play** takes Median XL out of the game folder and starts Diablo II alone. The files of Diablo II come back from the store. With `median_xl=true`, the stored Median XL version comes back, so the setting switches back and forth, offline too.

- Files of yours that Median XL brought go into `~/.d2launcher/backup/median-xl-<date>` first, the ones `keep` names stay
- A game folder copied before the store kept Diablo II asks for the Diablo II folder once
- D2GL comes along for `-3dfx`, the default
- The saves lie in the prefix under `Saved Games/Diablo II`, before 1.14 in the game folder
- D2Stats and the Median XL menu stay off

## D2Stats

With `d2stats=true`, **Play** starts D2Stats first, then the game through sigma-loader, which D2Stats reads it through. Both download at their first use. **Settings › Update D2Stats** brings the newest of both and keeps the D2Stats settings, notifier rules and sounds.

## Tweaks

A tweak is a script that changes the game folder. It shows its script, and **Install** runs it. D2Launcher brings two:

| Tweak | Installs |
| --- | --- |
| `cnc-ddraw` | The newest cnc-ddraw with its settings program |
| `d2gl` | The newest D2GL, for Median XL or for Diablo II |

Median XL brings D2GL. **Play** runs `d2gl` by itself when `-3dfx` finds no `glide3x.dll`.

A custom tweak is `~/.d2launcher/tweaks/<name>.sh`, its second line a comment that says what it does. It replaces a tweak of the same name. It runs in a folder of its own, with these variables:

| Variable | Holds |
| --- | --- |
| `D2_DIR` | The game folder |
| `D2_CACHE` | A folder for downloads that stays between runs |
| `WINEPREFIX` | Wine prefix of the game |

## Repair

- The store holds Diablo II as copied. A missing game folder comes back from there
- **Settings › Repair Game** rebuilds the game folder from the store, with Median XL when it is on. Saves and files in `keep` stay, other changed files go into `~/.d2launcher/backup/repair-<date>`

## Saves

- **Saves › Export** packs the saves into a zip
- **Saves › Import** unpacks one, after it backed up the current saves into `~/.d2launcher/backup`

## Log

Each start writes `~/.d2launcher/logs/d2launcher.log`, the four starts before it stay as `d2launcher.log.1` to `.4`. A line holds the time, its source and what happened:

```
2026-10-21 11:15:02  launcher  D2Launcher 5.0.0 on Arch Linux, kernel 7.2.11-zen1-1-zen, zenity 4.2.2
2026-10-21 11:15:09  launcher  Starting gamemoderun /home/player/.d2launcher/bin/wine/bin/wine Diablo II.exe -3dfx
2026-10-21 11:15:10  game      0130:err:ole:CoMarshalInterface Failed to marshal the interface
```

| Source | Writes |
| --- | --- |
| `launcher` | D2Launcher itself: settings, menu choices, downloads and their errors |
| `wine` | Wine programs D2Launcher runs, such as `wineboot` and `winecfg` |
| `game` | Diablo II and Wine while the game runs |
| `d2stats` | D2Stats |
| `tweak` | A tweak |

Wine leaves out its fixme lines, `WINEDEBUG` in `launch_options` sets what it writes. The game writes its own logs into `~/.d2launcher/bin/diablo2`, D2Stats into `~/.d2launcher/bin/d2-stats`.

## Files

| Path | Holds |
| --- | --- |
| `~/.d2launcher/d2launcher.conf` | The settings |
| `~/.d2launcher/logs` | The logs of the last five starts |
| `~/.d2launcher/bin/diablo2` | The game, with Median XL as `median_xl` sets it |
| `~/.d2launcher/bin/wine` | The bundled Wine |
| `~/.d2launcher/bin/d2-stats` | D2Stats |
| `~/.d2launcher/patches` | Diablo II and the stored Median XL versions, each file once |
| `~/.d2launcher/tweaks` | Custom tweaks |
| `~/.d2launcher/wineprefix` | The Wine prefix with the saves |
| `~/.d2launcher/backup` | The saves before an import or a new Wine, and the files Replace, Repair or `median_xl=false` set aside |
| `~/.cache/d2launcher` | The downloads of the tweaks |

**Note:** _Copied to another computer, `~/.d2launcher` plays there as before._

## Steam Deck

SteamOS brings everything D2Launcher needs, with its root left read-only.

- In Game Mode, **Diablo II** starts from **Add a Non-Steam Game**, without a compatibility tool
- The launcher's windows take touch and the trackpads, Steam+X opens the keyboard
- The game plays with a controller template for keyboard and mouse
- A Diablo II folder on the microSD card shows up under `/run/media` when choosing the folder

## Troubleshooting

| Problem | Way Out |
| --- | --- |
| Diablo II asks for its disc | Copy every `.mpq` of the discs into `~/.d2launcher/bin/diablo2` |
| The game shows no picture | The graphics driver lacks OpenGL. The log names what Wine missed |
| D2Stats shows nothing | Set `d2stats=true`, so **Play** starts the game through sigma-loader |
| Anything else | `~/.d2launcher/logs/d2launcher.log` names what failed |
