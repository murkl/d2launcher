# Reference

**?** in a menu opens this page at the section of the menu.

## Median XL

**Play** asks the Median XL server for a new version first. **Update** installs it, **Play &lt;version&gt;** starts the installed one. Without a connection or when the download fails, the installed version starts. The first start installs the newest version without a question.

- An update downloads only the files that changed and checks each against the sha1 the server names
- A file changed since the last update, or added by a tweak or by hand, is listed when the update names it. **Keep Mine** keeps it, **Replace** backs it up and replaces it
- A file that `keep` names is never listed, replaced or removed. Only a missing one comes back
- **Median XL › Check for Updates** asks the server at any time
- **Median XL › Choose Version** installs a stored version, the installed one too. It shows once a version is stored
- The store keeps the three newest versions of each channel and the installed one

## Diablo II Alone

With `median_xl=false`, **Play** builds the game folder anew from the store as Diablo II alone and starts it. With `median_xl=true`, it builds it with the newest stored Median XL version of the channel, so the setting switches back and forth, offline too.

- Saves and files that `keep` names stay, other changed files go into the backup, those of tweaks too
- Install the tweaks again after a switch
- The Median XL menu stays off

## Tweaks

A tweak is a script that changes the game folder. The menu names its game, and one for the other game than `median_xl` chooses does not run. A tweak shows its script, and **Install** runs it. D2Launcher brings five:

| Tweak | Installs | Settings |
| --- | --- | --- |
| `cnc-ddraw` | cnc-ddraw for `-ddraw` | **Settings › cnc-ddraw Settings**, `ddraw.ini` |
| `d2gl` | D2GL for `-3dfx`, for Diablo II alone | Ctrl+O in the game, `d2gl.ini` |
| `d2mxlutils` | D2MXLUtils for Median XL | Its own window, which also updates it |
| `plugy` | PlugY 14.03 with a shared stash, for Diablo II alone | `PlugY.ini` |
| `qol-pack` | Will Scarlet's QOL Mod Pack with PlugY and D2GL, for Diablo II 1.13d alone | `qol.ini`, `PlugY.ini`, launch options `-3dfx -direct -txt` |

**Play** runs `d2gl` by itself when `-3dfx` finds no `glide3x.dll`, offline once it is downloaded. Without a `d2gl.ini`, D2Launcher starts D2GL in fullscreen with sharp upscaling, Sharpen, FXAA, the HD cursor and Motion Prediction, and skips the intro. D2GL ignores `-w`. Alt+Enter in the game or `fullscreen=false` in `d2gl.ini` puts it in a window.

`plugy` opens the patcher of PlugY, and **Yes** installs it.

### D2MXLUtils

`d2mxlutils` installs D2MXLUtils into the game folder. Set these launch options to start it with the game:

```
~/.d2launcher/bin/diablo2/D2MXLUtils/d2mxlutils.sh %command% -3dfx
```

It reads the game through ptrace, which `kernel.yama.ptrace_scope=0` allows for every program of the user. Allow it until the next reboot:

```sh
sudo sysctl kernel.yama.ptrace_scope=0
```

**Note:** _D2MXLUtils reads Median XL under Wine from a release with [PR #20](https://github.com/synonymouse/D2MXLUtils/pull/20). `D2MXLUTILS_VERSION` raises it._

### Versions

A tweak installs a tested version. `tweak_env` sets another:

| Variable | Tweak | Holds |
| --- | --- | --- |
| `CNC_DDRAW_VERSION` | `cnc-ddraw` | A [release](https://github.com/FunkyFr3sh/cnc-ddraw/releases), such as `v7.1.0.0` |
| `D2GL_VERSION` | `d2gl` | A [release](https://github.com/bayaraa/d2gl/releases), such as `v1.3.3` |
| `D2MXLUTILS_VERSION` | `d2mxlutils` | A [release](https://github.com/synonymouse/D2MXLUtils/releases), such as `v1.27.8` |
| `QOL_COMMIT` | `qol-pack` | The full hash of a [commit](https://github.com/whipowill/d2-plugy-qol/commits/master) |

### Custom Tweaks

A custom tweak is `~/.d2launcher/tweaks/<name>.sh`, its second line a comment that says what it does, its third line `# Game: Median XL` or `# Game: Diablo II` for one game alone. It replaces a tweak of the same name. It runs in a folder of its own, with these variables:

| Variable | Holds |
| --- | --- |
| `D2_DIR` | The game folder |
| `D2_CACHE` | A folder for downloads that stays between runs |
| `WINE` | Wine that runs the game |
| `WINEPREFIX` | Wine prefix of the game |

`tweak_env` adds its variables. What the tweak prints to standard output shows after **Install**, each line a paragraph, a line indented by four spaces in monospace under the one before. A failure shows the end of all it printed.

## Saves

The saves of Median XL and Diablo II lie apart:

| Game | Saves |
| --- | --- |
| Median XL | `drive_c/users/<user>/AppData/Roaming/MedianXL` in the prefix |
| Diablo II | `drive_c/users/<user>/Saved Games/Diablo II` in the prefix |
| Diablo II before 1.14 | `save` in the game folder |

- **Saves › Export** packs the saves into a zip. It shows once there are saves
- **Saves › Import** unpacks one after it backed up the current saves. Saves of the same name are replaced, the others stay

## Settings

An entry shows only where it applies.

| Entry | Does |
| --- | --- |
| Configuration | Edits `~/.d2launcher/d2launcher.conf` |
| Wine Configuration | Opens the Wine configuration of the prefix |
| cnc-ddraw Settings | Opens the cnc-ddraw settings, after its tweak |
| Run Program | Runs a Windows program in the prefix |
| Repair Game | Rebuilds the game folder from the store |
| Reinstall Wine | Downloads the bundled Wine again |
| Update D2Launcher | Installs the newest release, in a copy unpacked by hand |

A copy unpacked by hand shows a notification at the start when a new release is out. **Update D2Launcher** checks it against its sha256 and restarts.

### Configuration

`~/.d2launcher/d2launcher.conf` holds the settings. A line is `setting=value`, a line starting with `#` is a comment, and `~/` stands for the home folder. A setting left out or empty keeps its default, `launch_options=%command%` starts the game without options. A mistake opens the editor again with its line. An empty file returns to the defaults.

| Setting | Default | Meaning |
| --- | --- | --- |
| `launch_options` | `-3dfx` | Command line of Diablo II, as in Steam |
| `wine` | empty, the bundled Wine | Wine that runs the game, such as `/usr/bin/wine` |
| `wine_version` | empty, `proton-11.0-3` | Release of [Kron4ek's Wine-Builds](https://github.com/Kron4ek/Wine-Builds/releases) for the bundled Wine, such as `11.23` |
| `prefix` | `~/.d2launcher/wineprefix` | Wine prefix of the game, an absolute path |
| `median_xl` | `true` | Median XL on top of Diablo II |
| `channel` | `public` | Median XL channel, `public` or `beta` |
| `keep` | empty | File in the game folder that Median XL updates leave untouched, such as `ddraw.ini`. One per line |
| `tweak_env` | empty, the tested versions | Another version of a tweak, such as `D2GL_VERSION=v1.3.3`. One per line, [all names](#versions) |

### Launch Options

`%command%` stands for the game, as in Steam. Without it, the options are the game's arguments.

| Launch Options | Starts |
| --- | --- |
| `-3dfx` | D2GL, which Median XL brings |
| `-ddraw` | D2GL over DirectDraw, cnc-ddraw after its tweak |
| `-3dfx -skiptobnet` | At the Median XL login |
| `-3dfx -ns` | Without sound |
| `gamemoderun %command% -3dfx` | With GameMode |
| `prime-run %command% -3dfx` | On the NVIDIA card of a laptop |
| `PULSE_LATENCY_MSEC=120 %command% -3dfx` | Without crackling sound |
| `gamescope -w 1920 -h 1080 -f -- %command% -3dfx` | In gamescope |
| `WINEDEBUG=warn+all %command% -3dfx` | With more of Wine in the log |

**Note:** _No shell runs the options. They split at spaces, and D2Launcher refuses quotes and ``; & | < > $ ` \ ( ) { }``. A program in front of `%command%` has to be installed._

## Wine

The bundled Wine is Proton in the WoW64 build of Kron4ek. It needs x86_64 and glibc. Elsewhere `wine` names another Wine. `wine_version` names another release of Kron4ek. D2Launcher checks the tested one against its sha256 and its version, another against the sha256 its release lists. Another Wine backs up the saves at its first use, then updates the prefix and takes the saves along.

D2Launcher keeps Wine apart from the system:

- Wine variables of the shell, such as `WINEDLLOVERRIDES`, stay away from the game. Set the ones it needs in `launch_options`
- `WINEDLLOVERRIDES` in `launch_options` replaces the one of D2Launcher and needs `ddraw=n,b` for `-ddraw`
- Windows programs get no menu entries or file types in the desktop

## Repair

- The store holds Diablo II as copied. A missing game folder comes back from there on **Restore**
- **Settings › Repair Game** rebuilds the game folder from the store, with the installed Median XL when it is on. Saves and files in `keep` stay, other changed files go into the backup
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
| `~/.d2launcher/backup` | The saves before an import or a new Wine, and the files Replace, Repair or a switch of `median_xl` set aside, each under its date |
| `~/.cache/d2launcher/tweaks` | The downloads of the tweaks |
| `~/.local/share/applications/d2launcher.local.desktop` | The menu entry of a copy unpacked by hand |

## Steam Deck

- Add **Diablo II** in Steam under **Add a Non-Steam Game** for Game Mode. It runs without a compatibility tool
- A Diablo II folder on the microSD card shows up under `/run/media` when choosing the folder

## Troubleshooting

| Problem | Way Out |
| --- | --- |
| Diablo II asks for its disc | Copy every `.mpq` of the discs into `~/.d2launcher/bin/diablo2` and name each in `keep` |
| The game shows no picture | Install the OpenGL driver of the graphics card. The log names what Wine missed |
