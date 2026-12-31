#!/bin/bash
# Set the wrapper's app icon: from the game's own .exe, or from any image file.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/common.sh
. "$ROOT/lib/common.sh"

usage() {
  cat <<EOF
Usage: scripts/tools/icon.sh [from-exe | IMAGE] --name NAME [--dir DIR]

  from-exe   Extract the icon embedded in the game's .exe (default)
  IMAGE      Use an image file instead (png, jpg, ico, icns, webp...)

The previous icon is kept as Configure.icns.bak inside the app.
EOF
}

SOURCE="from-exe"
while [ $# -gt 0 ]; do
  case "$1" in
    from-exe)  SOURCE="from-exe"; shift ;;
    --name) APP_NAME="${2:?}"; shift 2 ;;
    --dir)  APP_DIR="${2:?}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) die "Unknown argument: $1 (see --help)" ;;
    *) SOURCE="$1"; shift ;;
  esac
done

set_app_paths
require_app

WORK="$(mktemp -d "${TMPDIR:-/tmp}/gw-icon.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

# 1. Get a source image ---------------------------------------------------------
if [ "$SOURCE" = "from-exe" ]; then
  PROGRAM="$(get_program)" || true
  [ -n "${PROGRAM:-}" ] || die "The app has no program set."
  EXE="$PFX/drive_c${PROGRAM//\\//}"
  [ -f "$EXE" ] || die "Game exe not found: $EXE"
  IMG="$(python3 -I "$ROOT/lib/exe-icon.py" "$EXE" "$WORK/exeicon")" ||
    die "$(basename "$EXE") has no usable embedded icon. Pass an image file instead."
else
  [ -f "$SOURCE" ] || die "Image not found: $SOURCE"
  IMG="$SOURCE"
fi

# 2. Normalize to a square 1024 PNG --------------------------------------------
sips -s format png "$IMG" --out "$WORK/src.png" >/dev/null ||
  die "Could not read $(basename "$IMG") as an image."
W=$(sips -g pixelWidth "$WORK/src.png" | awk '/pixelWidth/{print $2}')
H=$(sips -g pixelHeight "$WORK/src.png" | awk '/pixelHeight/{print $2}')
[ "$W" -ge 32 ] || warn "The source icon is small (${W}px); it may look blurry."
SIDE=$(( W > H ? W : H ))
sips -z "$SIDE" "$SIDE" "$WORK/src.png" --out "$WORK/sq.png" >/dev/null
sips -z 1024 1024 "$WORK/sq.png" --out "$WORK/1024.png" >/dev/null

# 3. Build the icns and install it ----------------------------------------------
mkdir -p "$WORK/icon.iconset"
for s in 16 32 128 256 512; do
  sips -z "$s" "$s" "$WORK/1024.png" --out "$WORK/icon.iconset/icon_${s}x${s}.png" >/dev/null
  d=$((s * 2))
  sips -z "$d" "$d" "$WORK/1024.png" --out "$WORK/icon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$WORK/icon.iconset" -o "$WORK/icon.icns"

ICNS="$APP_CONTENTS/Resources/Configure.icns"
[ -f "$ICNS" ] && [ ! -f "$ICNS.bak" ] && cp "$ICNS" "$ICNS.bak"
cp "$WORK/icon.icns" "$ICNS"
touch "$APP_PATH"
ok "Icon updated for $APP_NAME"
info "If Finder still shows the old one, it refreshes on the next launch."
