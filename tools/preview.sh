#!/usr/bin/env bash
# Planches d'aperçu des modèles 3D (rendu logiciel, sans carte graphique ni fenêtre).
# Utilisation, depuis le dossier du projet :
#   tools/preview.sh weapons/assault_rifle.glb props/crate.glb
# Variable GODOT : chemin de l'exécutable Godot (sinon "godot").
set -e
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."
RUN="$GODOT --path . --rendering-driver opengl3 --resolution 800x600 --script tools/preview.gd --"
if command -v xvfb-run >/dev/null 2>&1 && [ -z "$DISPLAY" ]; then
  xvfb-run -a -s "-screen 0 1280x960x24" $RUN "$@"
else
  $RUN "$@"
fi
