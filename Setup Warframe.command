#!/bin/bash
# Friendly setup: double-click this file in Finder and answer a few questions
# in normal macOS dialogs; it then runs ./scripts/install.sh in this Terminal window.
# Speaks Spanish when the Mac is set to Spanish, English otherwise.
set -euo pipefail
cd "$(dirname "$0")"

ES=0
case "$(defaults read -g AppleLocale 2>/dev/null || echo en)" in es*) ES=1 ;; esac
t() { if [ "$ES" = 1 ]; then printf '%s' "$1"; else printf '%s' "$2"; fi; }

# Ask with an AppleScript dialog; prints the result, or fails if the user cancels.
dlg() { osascript -e "$1" 2>/dev/null; }
bye() { echo; echo "$(t 'Instalación cancelada. No se cambió nada.' 'Setup cancelled. Nothing was changed.')"; exit 0; }

TITLE=$(t 'Warframe para macOS (no oficial)' 'Warframe for macOS (unofficial)')

# 1. Welcome
dlg "display dialog \"$(t \
  'Este asistente crea Warframe.app con Wine y deja el juego listo.\n\n• Descarga el launcher oficial de Warframe\n• El juego ocupa unos 40 GB\n• Solo para Macs Apple Silicon (M1 o más nuevo)\n\nProyecto no oficial, sin relación con Digital Extremes.' \
  'This assistant builds Warframe.app with Wine and leaves the game ready.\n\n• Downloads the official Warframe launcher\n• The game needs about 40 GB\n• Apple Silicon Macs only (M1 or newer)\n\nUnofficial project, not affiliated with Digital Extremes.')\" \
  with title \"$TITLE\" buttons {\"$(t 'Cancelar' 'Cancel')\", \"$(t 'Continuar' 'Continue')\"} \
  default button 2 with icon note" >/dev/null || bye

# 2. App name
NAME=$(dlg "text returned of (display dialog \"$(t \
  '¿Cómo se llamará la app?' 'What should the app be called?')\" \
  default answer \"Warframe\" with title \"$TITLE\" \
  buttons {\"$(t 'Cancelar' 'Cancel')\", \"OK\"} default button 2)") || bye
NAME=${NAME//\//-}; [ -n "$NAME" ] || NAME="Warframe"

# 3. Graphics backend
BTN=$(dlg "button returned of (display dialog \"$(t \
  '¿Qué gráficos usar?\n\nDXMT es el más rápido y el recomendado. D3DMetal es el traductor de Apple (DirectX 12); se puede cambiar después con scripts/tools/renderer.sh.' \
  'Which graphics backend?\n\nDXMT is the fastest and the recommended one. D3DMetal is the Apple translator (DirectX 12); you can switch later with scripts/tools/renderer.sh.')\" \
  with title \"$TITLE\" buttons {\"$(t 'Cancelar' 'Cancel')\", \"D3DMetal\", \"DXMT $(t '(recomendado)' '(recommended)')\"} \
  default button 3)") || bye
RENDERER=dxmt; case "$BTN" in D3DMetal) RENDERER=d3dmetal ;; esac

# 4. FPS counter
BTN=$(dlg "button returned of (display dialog \"$(t \
  '¿Mostrar el contador de FPS (Metal HUD) dentro del juego?\n\nSe puede cambiar después con scripts/tools/hud.sh.' \
  'Show the FPS counter (Metal HUD) in the game?\n\nYou can change this later with scripts/tools/hud.sh.')\" \
  with title \"$TITLE\" buttons {\"$(t 'Cancelar' 'Cancel')\", \"$(t 'Mostrar' 'Show')\", \"$(t 'Ocultar' 'Hide')\"} \
  default button 3)") || bye
HUD_FLAG=""; [ "$BTN" = "$(t 'Mostrar' 'Show')" ] && HUD_FLAG="--hud"
HUD_LABEL="$BTN"

# 5. Official installer: the user downloads it from warframe.com and picks the file.
BTN=$(dlg "button returned of (display dialog \"$(t \
  'El instalador se descarga de la web oficial de Warframe.\n\nSi aún no lo tienes: pulsa Abrir warframe.com, descarga el instalador para PC (Warframe.msi) y vuelve a esta ventana.' \
  'The installer is downloaded from the official Warframe website.\n\nIf you do not have it yet: click Open warframe.com, download the PC installer (Warframe.msi) and come back to this window.')\" \
  with title \"$TITLE\" buttons {\"$(t 'Cancelar' 'Cancel')\", \"$(t 'Abrir warframe.com' 'Open warframe.com')\", \"$(t 'Ya lo tengo' 'I have it')\"} \
  default button 2 with icon note)") || bye
if [ "$BTN" = "$(t 'Abrir warframe.com' 'Open warframe.com')" ]; then
  open "https://www.warframe.com/download"
  dlg "display dialog \"$(t \
    'Cuando termine la descarga en el navegador, pulsa Continuar y elige el archivo descargado.' \
    'When the download finishes in the browser, click Continue and pick the downloaded file.')\" \
    with title \"$TITLE\" buttons {\"$(t 'Cancelar' 'Cancel')\", \"$(t 'Continuar' 'Continue')\"} \
    default button 2" >/dev/null || bye
fi
MSI=$(dlg "POSIX path of (choose file with prompt \"$(t \
  'Elige el instalador oficial (Warframe.msi)' 'Pick the official installer (Warframe.msi)')\" \
  default location (path to downloads folder))") || bye
case "$MSI" in
  *.msi) ;;
  *) dlg "display dialog \"$(t \
       'Ese archivo no es el instalador: debe ser el Warframe.msi de warframe.com.' \
       'That file is not the installer: it must be the Warframe.msi from warframe.com.')\" \
       with title \"$TITLE\" buttons {\"OK\"} default button 1 with icon stop" >/dev/null || true
     bye ;;
esac

# 6. Confirm and run
dlg "display dialog \"$(t 'Listo para instalar:' 'Ready to install:')\n\n\
$(t 'Nombre' 'Name'): $NAME.app\n\
$(t 'Gráficos' 'Graphics'): $RENDERER\n\
FPS: $HUD_LABEL\n\
$(t 'Instalador' 'Installer'): $(basename "$MSI")\n\n$(t \
  'La descarga del juego tarda; puedes seguir el avance en esta ventana de Terminal.' \
  'The game download takes a while; follow the progress in this Terminal window.')\" \
  with title \"$TITLE\" buttons {\"$(t 'Cancelar' 'Cancel')\", \"$(t 'Instalar' 'Install')\"} \
  default button 2 with icon caution" >/dev/null || bye

# shellcheck disable=SC2086  # HUD_FLAG is one optional flag
./scripts/install.sh --yes --launch --name "$NAME" --renderer "$RENDERER" --msi "$MSI" $HUD_FLAG

dlg "display dialog \"$(t \
  'Instalación terminada. El launcher de Warframe se abrirá para descargar el juego.' \
  'Setup finished. The Warframe launcher will open to download the game.')\" \
  with title \"$TITLE\" buttons {\"OK\"} default button 1 with icon note" >/dev/null || true
