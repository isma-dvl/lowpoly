#!/usr/bin/env bash
# Vignettes et aperçus des cartes (voir tools/preview_maps.gd). Variable GODOT = exécutable Godot.
set -e
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."
RUN="$GODOT --path . --rendering-driver opengl3 --resolution 960x540 --script tools/preview_maps.gd --"
if command -v xvfb-run >/dev/null 2>&1 && [ -z "$DISPLAY" ]; then
  xvfb-run -a -s "-screen 0 1280x960x24" $RUN "$@"
else
  $RUN "$@"
fi
