# Test results

Every piece of this wrapper comes from a third party (Wine, CrossOver code, the
Sikarugir template, DXMT, D3DMetal), so before recommending it we verified the
install, the game itself, the tools and the performance on real hardware. This
page records what was tested, the results, and the defaults chosen from them.

## Test machines

| Mac | macOS | Role |
|---|---|---|
| Mac mini M4 (10-core GPU, 16 GB) | 15.7.7 | Full test machine: everything below ran here (2026-11-18 to 2026-12-09) |
| MacBook Pro M2 Pro | 27.2 | Wrapper build and script tests only; the game was not play-tested here |

## What was tested and passed

**Install.** `./scripts/install.sh` end to end on a clean Mac (wrapper build, Wine prefix,
silent install of the official `Warframe.msi`, launcher reaches Warframe's servers);
re-runs reuse the cached template and engine; it refuses to overwrite an existing
app; unknown options are rejected. `Start Warframe Setup.command` end to end by
double-click: dialogs in Spanish and English, the official installer downloaded by
the user from warframe.com, file picker, full second install.

**Game.** Full ~40 GB download; login; orbiter; missions with audio; Cmd+Tab;
windowed mode and live resolution changes; quit and reopen; game updates through
the launcher (2026-11-19, and a ~3.3 GB one on 2026-12-09 to build 2026.12.08 —
verified in the logs: launcher finished cleanly and the game relaunched on DXMT,
DirectX 11, borderless, with zero graphics errors). Backends: DXMT (DirectX 11) and D3DMetal (DirectX 11
and 12), each confirmed really in use by inspecting the game process.

**Tools.** `scripts/tools/status.sh`, `scripts/tools/renderer.sh` (switch verified on the next
launch), `scripts/tools/hud.sh` on/off, `scripts/tools/watch-log.sh` (live filter plus full saved
copy per session), `./scripts/uninstall.sh` to the Trash and `--delete`, and the Mole
whitelist protecting the launcher and game data.

## Performance

Frame cost measured from the game's own streaming statistics in `EE.log`
("ms/frame" during asset loads), so scenes differ a little between runs; read it
as a proxy, not a benchmark. All on the M4, 1720×720 borderless, Medium settings.
16.7 ms is the 60 FPS budget.

| Setup | Avg ms/frame | Notes |
|---|---|---|
| **DXMT, DirectX 11** | **7.9** | Plains of Eidolon; no frame over 25 ms; steady 60 FPS capped |
| D3DMetal, DirectX 11 | 11.9 | Cetus quest mission, 4-player squad |
| D3DMetal, DirectX 12 (warm shader cache) | 10.6–17.6 | 10.6 after a restart (cache on disk works); 23.4 on the very first run while shaders compile |
| DXMT + Retina (native 3440×1440) | 22.7 | ~3× the frame cost; ~30–35 FPS |
| DXMT + Retina + FSR 3 Quality | 23.2 | FSR did not win the cost back on an M4 |

Stability: no crashes in any session (about 4 hours of logged play across 8
sessions). The only in-game stutter sources were first-time shader compiles
(DX12's disk cache removes them after the first run; DXMT keeps its own cache in
macOS's per-user cache folder) and loading screens.

## Defaults, and why

| Default | Reason |
|---|---|
| **DXMT + DirectX 11** | Fastest in every comparison above. `install.sh` and `scripts/tools/renderer.sh` preset the launcher's DirectX version to match the backend |
| **Borderless fullscreen** | Exclusive fullscreen loops at 800×600 on DXMT and minimizes on every Cmd+Tab on D3DMetal; `install.sh` writes a starter `EE.cfg` with Borderless |
| **FPS counter off** | Most players don't want it; `scripts/tools/hud.sh on` or `install.sh --hud` enables it |
| **Retina mode off** | On an M4 the native-resolution image costs ~3× per frame and FSR does not recover it; worth revisiting on Pro/Max GPUs |
| **Game install folder: the launcher's own default** | Under Wine the launcher proposes `C:\windows\Warframe` (inside the app bundle either way); the launcher asks, so it is the user's choice at install time and the script does not preset it |
| **Wine's `+loaddll` debug channel kept** | It only prints when a DLL loads (mostly at startup), so it has no measurable in-game cost, and it is what shows which renderer DLLs were really loaded |

Also verified: the wrapper already advertises AVX to the game
(`ROSETTA_ADVERTISE_AVX=1` is built into Sikarugir's launcher). On macOS 15
Rosetta did not expose the XSAVE/OSXSAVE CPUID bits, so Warframe declined AVX
with a harmless startup warning. Re-tested on macOS 27.3 (2026-12-31): Rosetta
now exposes XSAVE/OSXSAVE too (CPUID probe: `XCR0=0x7`, YMM enabled), the
warning is gone and the game reports AVX/AVX2/FMA3 in use. Nothing to
configure either way.

## Known limits

- Exclusive fullscreen is not recommended on either backend (see defaults above).
- DirectX 12's very first run stutters while its shader cache builds.
- Occasional game-side log errors (`worldState.php` error 4, DTLS warnings in one
  multiplayer session) come from the game or the network, not the wrapper.
