#!/bin/bash
# Show or switch the Metal performance HUD (the FPS counter drawn by macOS).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/common.sh
. "$ROOT/lib/common.sh"

usage() {
  cat <<EOF
Usage: scripts/tools/hud.sh [status|on|off] [--name NAME] [--dir DIR]

  status     Show whether the FPS counter is on (default)
  on         Show the FPS counter (Metal performance HUD) in the game
  off        Hide it

Changes apply the next time the app is opened. The HUD's position can be
moved with the MTL_HUD_ALIGNMENT variable; see docs/HOW-IT-WORKS.md.
EOF
}

ACTION="status"
while [ $# -gt 0 ]; do
  case "$1" in
    status|on|off) ACTION="$1"; shift ;;
    --name) APP_NAME="${2:?}"; shift 2 ;;
    --dir)  APP_DIR="${2:?}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Unknown argument: $1 (see --help)" ;;
  esac
done

set_app_paths
require_app

hud_label() { [ "$(plist_get METAL_HUD)" = "1" ] && echo "on" || echo "off"; }

if [ "$ACTION" = "status" ]; then
  echo "$APP_PATH"
  echo "FPS counter (Metal HUD): $(hud_label)"
  exit 0
fi

if [ "$ACTION" = "on" ]; then plist_set_int METAL_HUD 1; else plist_set_int METAL_HUD 0; fi
ok "FPS counter (Metal HUD) turned $ACTION"
if app_is_running; then
  warn "$APP_NAME is running. Quit it and open it again for the change to apply."
fi
