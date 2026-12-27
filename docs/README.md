<div align="center">

<img src="banner.png" alt="D2Launcher">

<p><b>Diablo II</b> on Linux, with Median XL and tweaks.</p>

**[➜ Reference](REFERENCE.md)** · **[➜ Contributing](CONTRIBUTING.md)**

<p>
  <a href="https://aur.archlinux.org/packages/d2launcher"><img src="https://img.shields.io/aur/version/d2launcher?style=flat-square&label=aur&color=b08d3c" alt="AUR version"></a>
  <a href="https://github.com/murkl/d2launcher/releases/latest"><img src="https://img.shields.io/github/v/release/murkl/d2launcher?style=flat-square&label=release&color=b08d3c" alt="Latest release"></a>
  <a href="https://hosted.weblate.org/engage/d2launcher/"><img src="https://img.shields.io/weblate/progress/d2launcher?style=flat-square&label=weblate&color=b08d3c" alt="Translated on Weblate"></a>
  <a href="../LICENSE"><img src="https://img.shields.io/github/license/murkl/d2launcher?style=flat-square&color=b08d3c" alt="License"></a>
</p>

</div>

**Note:** _D2Launcher needs an original Diablo II with Lord of Destruction, installed in full from the discs or the Blizzard download. Any version works, Median XL brings its own files. Diablo II: Resurrected does not work._

## Features

- Setup from a single Diablo II folder
- Game options, variables and wrappers such as GameMode
- Sharp D2GL upscaling from the first start
- Tweaks for cnc-ddraw, D2MXLUtils, D2Stats, Offline Tools, PlugY and the QOL Mod Pack
- Diablo II with or without Median XL
- Verified Median XL updates that keep changed files
- Automatic backups of the saves, with restore, export and import
- Bundled Wine, no 32-bit libraries needed
- Choice of Median XL, Wine and tweak versions
- English and German, translated on [Weblate](https://hosted.weblate.org/engage/d2launcher/)
- Runs on x86_64 distributions with glibc and the Steam Deck

## Installation

### Arch Linux

Install D2Launcher from the **[AUR](https://aur.archlinux.org/packages/d2launcher)** with paru or yay:

```sh
paru -S d2launcher
```

### Other Distributions

Install the required packages:

| Distribution | Command |
| --- | --- |
| Debian, Ubuntu, Linux Mint, Pop!_OS | `sudo apt install zenity curl jq zip unzip diffutils gettext-base` |
| Fedora | `sudo dnf install zenity curl jq zip unzip diffutils gettext-runtime` |
| openSUSE | `sudo zypper install zenity curl jq zip unzip diffutils gettext-runtime` |

Download `d2launcher-<version>.tar.gz` under **Assets** of the newest **[➜ Release](https://github.com/murkl/d2launcher/releases/latest)**, unpack it into a permanent folder and start `d2launcher` in it. It adds **Diablo II** to the app menu.

**Note:** _SteamOS brings the required packages. On the Steam Deck, unpack and start D2Launcher in Desktop Mode._

## First Start

Needs internet and free space of twice the Diablo II folder plus a few GB for Wine and Median XL.

1. Copy the Diablo II folder to the computer
2. Start **Diablo II** from the app menu and choose the folder. D2Launcher copies it and downloads Wine and Median XL
3. Start the game with **Play**

<br>

<p align="center"><sub>Diablo is a trademark of Blizzard Entertainment, Median XL the work of its team. D2Launcher belongs to neither.</sub></p>
