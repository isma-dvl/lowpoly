#!/usr/bin/env bash
# Régénère les scènes de cartes (maps/*/map.tscn) à partir des props et textures.
# Ordre complet : python3 tools/gen_textures.py ; python3 tools/build_assets.py ; (import Godot) ; tools/build_maps.sh
set -e
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
"$GODOT" --headless --path . --script tools/build_maps.gd 2>&1 | grep -v "mesh_get_surface\|Parameter \"m\"\|ALSA\|audio\|ObjectDB\|at: cleanup\|^$\|Godot Engine"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
