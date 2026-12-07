#!/usr/bin/env bash
# open-url: handler único de http/https. Elige el selector de navegador según el
# shell que esté corriendo en esta sesión, así sirve para cualquier escritorio
# y se registra una sola vez en el mimeapps.list general.
#
#   Noctalia  -> launcher en modo /br (plugin megatux/browser-picker)
#   DMS       -> dms open (selector de DankMaterialShell)
#   otro      -> browser-selector-gui.sh (zenity)
#
# Uso: open-url.sh <URL>   (registrado vía browser-selector-open.desktop)
#
# El .desktop se llama browser-selector-* para que todos los selectores lo excluyan
# de su lista de navegadores y no haya bucles.

url="${1:-}"
bin_dir="$(dirname "$(readlink -f "$0")")"

noctalia_running() {
  command -v noctalia >/dev/null && noctalia msg status >/dev/null 2>&1
}

noctalia_has_picker() {
  noctalia msg plugins list 2>/dev/null | grep -q '^megatux/browser-picker .* enabled'
}

dms_running() {
  # El backend de DMS (`dms run` o el servicio systemd) queda como proceso "dms".
  command -v dms >/dev/null && pgrep -u "$(id -u)" -x dms >/dev/null
}

if noctalia_running && noctalia_has_picker; then
  # "/" = provider_prefix por defecto del launcher; "br" = prefix del plugin.
  exec noctalia msg panel-open launcher "${BROWSER_PICKER_PREFIX:-/}br $url"
elif dms_running; then
  exec dms open "$url"
else
  exec "$bin_dir/browser-selector-gui.sh" "$url"
fi
