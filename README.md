# Unofficial Warframe Wrapper for macOS

Play the Windows version of Warframe on an Apple Silicon Mac, for free, using a Wine
engine built from CodeWeavers' open-source CrossOver code.

> **Unofficial.** This project is not affiliated with, endorsed by, or supported by
> Digital Extremes. Warframe is a trademark of Digital Extremes Ltd. Running the game
> through Wine is not officially supported; use it at your own risk.

[Leer en español](README.es.md)

![The Warframe launcher running on macOS through the wrapper](docs/images/launcher.png)

*The Windows launcher running on a Mac mini M4. Artwork © Digital Extremes.*

## Install

Open **Terminal** (press Cmd+Space, type "Terminal"), paste this line and press Enter:

```bash
/bin/bash -c "$(curl -fsSL https://github.com/jgptrd/warframe-macos-wrapper/releases/latest/download/Start.Warframe.Setup.command)"
```

Everything else happens in normal macOS dialogs (name, graphics, FPS counter): it
fetches the project's scripts (checksum-verified), sends you to warframe.com to
download the official installer yourself, and builds **Warframe.app**. Opening it,
the official launcher downloads the game (~40 GB). Near the end, macOS asks for
your password once, to allow multiplayer through the firewall (cancelling just
skips that).

**Prefer a file you double-click?** Download `Start-Warframe-Setup.zip` from the
[latest release](https://github.com/jgptrd/warframe-macos-wrapper/releases/latest),
open it and double-click `Start Warframe Setup.command`. macOS blocks it the first
time (it is not notarized by Apple): go to **System Settings → Privacy & Security**,
scroll down, press **Open Anyway**, and double-click it again.

You need: an Apple Silicon Mac (M1 or newer), macOS 14.6+, about 60 GB free, and
Rosetta 2 (`softwareupdate --install-rosetta --agree-to-license`).

## What it does

Warframe has no native macOS client. This project contains **only scripts**. They
build a `Warframe.app` on your Mac from pieces downloaded from their official
sources, pinned and checksum-verified:

| Piece | Source |
|---|---|
| Wrapper template (the `.app` shell, DXMT, D3DMetal, MoltenVK) | [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) GitHub releases |
| Wine engine `WS12WineCX24.0.7_7` (built from CrossOver 24.0.7 open source) | Sikarugir Engines releases |
| Warframe installer and game | Digital Extremes (`content.warframe.com`) and the official launcher |

Nothing from Digital Extremes, Apple or Sikarugir is stored in this repository.
Every test passes on an M4 Mac mini: full install, login, and missions at a steady
60 FPS on Medium settings with DXMT, the default ([docs/TESTING.md](docs/TESTING.md)).

## From the terminal

```bash
git clone https://github.com/jgptrd/warframe-macos-wrapper.git
cd warframe-macos-wrapper
./scripts/install.sh
```

Options, graphics switching, logs, FPS counter, firewall and uninstall:
[docs/COMMANDS.md](docs/COMMANDS.md).

## More

- [docs/COMMANDS.md](docs/COMMANDS.md) — every command and option.
- [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md) — the process the installer automates
  and the layout inside the app.
- [docs/TESTING.md](docs/TESTING.md) — test results and the defaults chosen from them.
- [THIRD_PARTY.md](THIRD_PARTY.md) — third-party components and trademarks.

## Credits and licenses

The scripts in this repository are MIT licensed ([LICENSE](LICENSE)) and were written
with the help of an AI coding assistant ([Claude Code](https://claude.com/claude-code)
by Anthropic), directed and tested on real Macs by the maintainer. Review the scripts
before running them, as you would with any code from the internet.

This project only exists thanks to the work of others: **[Sikarugir](https://github.com/Sikarugir-App)**
(Gcenx and contributors) for the wrapper template and Wine engines;
**[CodeWeavers](https://www.codeweavers.com/)** for publishing the CrossOver source and
the **[Wine project](https://www.winehq.org/)**; **[DXMT](https://github.com/3Shain/dxmt)**
by 3Shain; **Apple** for D3DMetal (Game Porting Toolkit) and the **Khronos Group** for
MoltenVK; **[Mole](https://github.com/tw93/Mole)** by tw93; and **Digital Extremes**
for Warframe.
