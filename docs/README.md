<div align="center">

<img src="banner.png" alt="D2Launcher">

<p><b>Median XL</b> for Diablo II on Linux.</p>

**[➜ Reference](REFERENCE.md)** · **[➜ Contributing](CONTRIBUTING.md)**

<p>
  <a href="https://aur.archlinux.org/packages/d2launcher"><img src="https://img.shields.io/aur/version/d2launcher?style=flat-square&label=aur&color=b08d3c" alt="AUR version"></a>
  <a href="https://github.com/murkl/d2launcher/releases/latest"><img src="https://img.shields.io/github/v/release/murkl/d2launcher?style=flat-square&label=release&color=b08d3c" alt="Latest release"></a>
  <a href="../LICENSE"><img src="https://img.shields.io/badge/license-MIT-b08d3c?style=flat-square" alt="License"></a>
</p>

</div>

**Note:** _D2Launcher needs an original Diablo II with Lord of Destruction, installed in full from the discs or the Blizzard download. Any version works, Median XL brings its own files. Diablo II: Resurrected does not work._

## Features

- Set up by choosing one folder
- Median XL updates file by file, each checked
- Changed files stay through updates
- Recent Median XL versions at hand
- Diablo II alone with one setting
- Launch options as in Steam
- Sharp graphics from the first start
- D2Stats with one setting
- Tweaks for D2GL and cnc-ddraw
- Repair of the game folder
- Export and import of the saves
- Bundled Wine, no 32-bit libraries
- Runs on any x86_64 distribution and the Steam Deck

## Installation

### Arch Linux

From the **[AUR](https://aur.archlinux.org/packages/d2launcher)**:

```sh
paru -S d2launcher
```

### Other Distributions

Install what D2Launcher needs. Wine comes with it.

| Distribution | Command |
| --- | --- |
| Debian, Ubuntu, Linux Mint, Pop!_OS | `sudo apt install zenity curl jq zip unzip` |
| Fedora | `sudo dnf install zenity curl jq zip unzip` |
| openSUSE | `sudo zypper install zenity curl jq zip unzip` |

Unpack the newest **[➜ release](https://github.com/murkl/d2launcher/releases/latest)** and start `d2launcher` in it. It adds itself to the app menu.

### Steam Deck

In Desktop Mode, unpack the newest **[➜ release](https://github.com/murkl/d2launcher/releases/latest)** and start `d2launcher` in it. For Game Mode, add **Diablo II** in Steam under **Add a Non-Steam Game**.

## First Start

Start **Diablo II** from the app menu and choose the Diablo II folder. D2Launcher copies it and sets up Wine and Median XL. Then **Play** starts the game.

<br>

<p align="center"><sub>Copyright © <a href="https://moritz-schaal.de">Moritz Schaal</a>. Licensed under <a href="../LICENSE">MIT</a>. Diablo is a trademark of Blizzard Entertainment, Median XL the work of its team. D2Launcher belongs to neither.</sub></p>
