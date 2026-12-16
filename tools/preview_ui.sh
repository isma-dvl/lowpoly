#!/usr/bin/env bash
# Captures de l'interface (menu, paramètres, HUD). Variable GODOT = exécutable Godot.
set -e
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."
RUN="$GODOT --path . --rendering-driver opengl3 --resolution 1280x720 --script tools/preview_ui.gd --"
if command -v xvfb-run >/dev/null 2>&1 && [ -z "$DISPLAY" ]; then
  xvfb-run -a -s "-screen 0 1400x900x24" $RUN "$@"
else
  $RUN "$@"
fi
