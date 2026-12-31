# Commands

Everything here is optional: the normal path is `Start Warframe Setup.command`.
These are for the terminal, from the project folder (`git clone`, or the
`Warframe-macOS-Wrapper.zip` of a release).

## Install options

`./scripts/install.sh --help` lists all. The most useful:

| Option | Purpose |
|---|---|
| `--msi ~/Downloads/Warframe.msi` | Use an installer you already downloaded |
| `--renderer d3dmetal` | Start with Apple's D3DMetal instead of DXMT |
| `--hud` | Show an FPS counter in the game (off by default) |
| `--name "Warframe 2"` | Build a second copy |
| `--launch` | Open the app when done |

## Graphics backends

| Backend | DirectX | Notes |
|---|---|---|
| **DXMT** (default) | 11 | Open source and the fastest on an M4 Mac mini. The launcher is set to **DirectX 11** for you. Some stutter while shaders compile on the first runs; DXMT caches them after. |
| **D3DMetal** | 11 and 12 | Apple's translator, bundled in Sikarugir's template. `scripts/tools/renderer.sh d3dmetal` sets the launcher to **DirectX 12**, which keeps a shader cache: slow on the first run, close to DXMT after. |

```bash
scripts/tools/renderer.sh            # show the current backend
scripts/tools/renderer.sh d3dmetal   # switch (applies the next time the app opens)
scripts/tools/renderer.sh dxmt
```

## Status, logs, icon and uninstall

```bash
scripts/tools/status.sh              # engine, backend, download size, last launcher log lines
scripts/tools/hud.sh on              # show the FPS counter (Metal HUD); "off" hides it
scripts/tools/firewall.sh allow      # permanent firewall rule: no more "accept incoming connections?" dialogs
scripts/tools/icon.sh from-exe       # re-apply the app icon from the launcher's exe (or pass an image file)
scripts/tools/watch-log.sh           # follow the game's log live while playing (--all for every line);
                                     # also saves the full log, which the game overwrites on each launch
./scripts/uninstall.sh               # moves Warframe.app (and the game data inside it) to the Trash
./scripts/uninstall.sh --delete      # deletes it permanently instead
```

## Cleaning tools

The game data lives **inside** `Warframe.app`, in a folder named `Cache.Windows`.
It is the game, not a cache. Wine also keeps running files in the system temp folder
(`winetemp-*`, `.wine-*`). Cleaners must not touch these while the app is open.
If you use [Mole](https://mole.fit) with a custom whitelist, `install.sh` adds the
right exclusions automatically.
