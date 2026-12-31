#!/bin/bash
# Allow the wrapper's games through the macOS firewall, permanently.
#
# Why: Wine starts each game from a per-launch copy of wine-preloader in a
# random temp path, so the firewall's "Allow" is never remembered and macOS
# asks again every session. The copies are byte-identical to wine-preloader,
# and the firewall matches by content hash, so one rule on wine-preloader
# covers every game and every launch (until the Wine engine is updated).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/common.sh
. "$ROOT/lib/common.sh"

usage() {
  cat <<EOF
Usage: scripts/tools/firewall.sh [allow|status] [--name NAME] [--dir DIR]

  allow    Add a permanent firewall rule for the app's wine-preloader
           (asks for your administrator password once)
  status   Show whether the macOS firewall is on (default)
EOF
}

ACTION="status"
while [ $# -gt 0 ]; do
  case "$1" in
    allow|status) ACTION="$1"; shift ;;
    --name) APP_NAME="${2:?}"; shift 2 ;;
    --dir)  APP_DIR="${2:?}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Unknown argument: $1 (see --help)" ;;
  esac
done

set_app_paths
require_app

SFW=/usr/libexec/ApplicationFirewall/socketfilterfw
PRELOADER="$APP_CONTENTS/SharedSupport/wine/bin/wine-preloader"
[ -f "$PRELOADER" ] || die "wine-preloader not found in $APP_NAME.app"

fw_on() { "$SFW" --getglobalstate 2>/dev/null | grep -q "enabled\|State = 1"; }

if [ "$ACTION" = "status" ]; then
  if fw_on; then
    echo "macOS firewall: on"
    echo "If games keep asking to accept incoming connections, run:"
    echo "  scripts/tools/firewall.sh allow --name \"$APP_NAME\""
  else
    echo "macOS firewall: off (games will not be asked)"
  fi
  exit 0
fi

if ! fw_on; then
  ok "The macOS firewall is off; no rule needed."
  exit 0
fi

info "macOS will ask for your administrator password (Cancel just skips this)."
if /usr/bin/osascript -e "do shell script \"$SFW --add '$PRELOADER' && $SFW --unblockapp '$PRELOADER'\" with administrator privileges" >/dev/null 2>&1; then
  ok "Firewall rule added: games in this wrapper accept connections without asking."
else
  warn "Skipped. macOS will keep asking when a game listens for other players."
  warn "Run later: scripts/tools/firewall.sh allow --name \"$APP_NAME\""
  exit 1
fi
