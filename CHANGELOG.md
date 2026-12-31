# Changelog

## 0.1.0 — 2026-12-31

### Changed
- Repository layout: everything the installer needs lives in `scripts/`
  (`scripts/install.sh`, `scripts/uninstall.sh`, `scripts/lib`, `scripts/tools`).
- The download is now ONE file: `Start Warframe Setup.command` (shipped as
  `Start-Warframe-Setup.zip`). The command fetches the project's scripts from the
  matching release itself, SHA-256-verified, into Application Support — or uses the
  `scripts/` folder next to it when run from a clone or the full zip.
- README trimmed to install + essentials; commands, options, backends and cleaning
  notes moved to `docs/COMMANDS.md`.
- Sikarugir template pinned at 1.0.31 (was 1.0.27): newer DXMT/D3DMetal/MoltenVK
  translators, verified by building and running a wrapper on macOS 27.3.
- AVX notes in `docs/TESTING.md` and `docs/HOW-IT-WORKS.md` updated: from macOS 27
  Rosetta exposes XSAVE/OSXSAVE, so the game now uses AVX/AVX2/FMA3 (verified in
  its log; on macOS 15 it fell back to SSE with a harmless warning).
- `docs/TESTING.md` is now a public test-results page (what was tested, the numbers,
  and the defaults chosen from them); the working checklist served its purpose and
  every item passed. The "work in progress" banner is gone from both READMEs.

### Added
- `install.sh`: builds `Warframe.app` from Sikarugir template 1.0.27 and the
  CrossOver 24.0.7-based engine `WS12WineCX24.0.7_7` (pinned, SHA-256 verified),
  creates the Wine prefix, installs the official Warframe launcher silently and sets
  the app to open it. Options: `--name`, `--dir`, `--msi`, `--renderer`,
  `--skip-installer`, `--launch`, `--yes`.
- `tools/renderer.sh`: switch between DXMT and D3DMetal. It also sets the launcher's DirectX
  version to match (DirectX 11 for DXMT, DirectX 12 for D3DMetal).
- `install.sh` presets the launcher's DirectX version and starts the game in borderless
  fullscreen (exclusive fullscreen loops on DXMT).
- `tools/status.sh`: engine, backend, game data size and launcher log.
- `Start Warframe Setup.command`: double-click setup that asks name, graphics backend and
  FPS counter in macOS dialogs (Spanish or English), opens warframe.com so the user
  downloads the official installer themselves, and runs the install with it.
- `tools/hud.sh`: turn the in-game FPS counter (Metal HUD) on or off; `install.sh --hud`
  turns it on at install time (off by default).
- App icon: `scripts/tools/icon.sh` reads the Lotus icon out of the launcher's own
  exe on the user's Mac (`scripts/lib/exe-icon.py`, a stdlib PE resource parser) and
  `install.sh` applies it; no image is stored in the repository. The tool also
  accepts any image. See `THIRD_PARTY.md` for the trademark notice.
- READMEs: screenshot of the launcher running on macOS (`docs/images/launcher.png`).
- `uninstall.sh`: moves the app to the Trash (or `--delete`), optional cache purge.
- `tools/watch-log.sh`: follows the game's `EE.log` live, filtered to graphics,
  settings, warnings, errors and load stalls (`--all` for every line). Saves the full
  log to `SharedSupport/Logs/EE-<date>-<time>.log` (newest 10 kept, `--no-save` to skip),
  because the game overwrites `EE.log` on every launch.
- Mole whitelist integration so cleanups never touch the wrapper or Wine's temp files.
- Documentation: README (English and Spanish), how it works, testing checklist,
  third-party notices, credits and a notice that the project was made with AI assistance.
