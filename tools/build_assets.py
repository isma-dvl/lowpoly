#!/usr/bin/env python3
"""
Génère tous les modèles .glb du projet dans assets/<catégorie>/<nom>.glb

Utilisation (depuis le dossier du projet) :
    python3 tools/build_assets.py            # tout régénérer
    python3 tools/build_assets.py crate      # seulement les modèles dont le nom contient "crate"
"""
import importlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PROJECT = os.path.dirname(HERE)
sys.path.insert(0, HERE)

def main():
    wanted = [a.lower() for a in sys.argv[1:]]
    models_dir = os.path.join(HERE, "models")
    count = 0
    for filename in sorted(os.listdir(models_dir)):
        if not filename.endswith(".py") or filename.startswith("_"):
            continue
        module = importlib.import_module("models." + filename[:-3])
        if wanted and not any(w in module.NAME.lower() for w in wanted):
            continue
        # Un module peut produire plusieurs fichiers (variantes de couleur) via build_all().
        outputs = module.build_all() if hasattr(module, "build_all") else [(module.NAME, module.build())]
        for name, model in outputs:
            out = os.path.join(PROJECT, "assets", module.CATEGORY, name + ".glb")
            size = model.save(out)
            print("  %-34s %6.1f Ko" % (os.path.relpath(out, PROJECT), size / 1024.0))
            count += 1
    print("%d modèle(s) généré(s)." % count)

if __name__ == "__main__":
    main()
