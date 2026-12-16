# Outils de création d'assets

Ce dossier est ignoré par Godot (`.gdignore`) : il ne fait pas partie du jeu exporté.

## Générer les modèles 3D

Python 3 seul (aucune bibliothèque à installer).

```
python3 tools/build_assets.py            # régénère tout dans assets/
python3 tools/build_assets.py rifle      # seulement les modèles dont le nom contient « rifle »
```

Chaque fichier de `tools/models/` décrit un modèle (`CATEGORY`, `NAME`, `build()`).
La bibliothèque `lowpoly.py` fournit les formes (`box`, `chamfer_box`, `cylinder`, `sphere`,
`frustum`, `wedge`, `Mesh.hull` pour toute forme convexe), les matériaux nommés, les groupes et
les points d'accroche. Exemple minimal :

```python
import lowpoly as lp
CATEGORY, NAME = "props", "table"

def build():
    m = lp.Model("Table")
    m.mat("wood", (0.6, 0.4, 0.25), roughness=0.9)
    m.add(None, "Top", lp.chamfer_box(1.4, 0.08, 0.8, 0.01), "wood", (0, 0.8, 0))
    for x in (-1, 1):
        for z in (-1, 1):
            m.add(None, "Leg", lp.box(0.08, 0.8, 0.08), "wood", (x * 0.62, 0.4, z * 0.32))
    return m
```

## Voir le résultat (aperçus)

```
GODOT=/chemin/vers/godot tools/preview.sh weapons/assault_rifle.glb props/crate.glb
```

Produit dans `tools/previews/` une planche de 4 angles par modèle (3/4 avant, profil, 3/4 arrière,
dessus), rendue par Godot lui-même, sans fenêtre ni carte graphique (Linux : `xvfb` nécessaire
si aucun écran). Les points magenta sont les points d'accroche (noeuds vides).

## Voir le personnage en situation

```
GODOT=/chemin/vers/godot tools/preview_poses.sh              # immobile, course, sprint, glissade, visée, mort
GODOT=/chemin/vers/godot tools/preview_poses.sh --hitboxes   # avec les zones de dégâts (tête rouge, torse jaune, jambes vertes)
```

Les images `pose_*.png` sont écrites dans `tools/previews/`. Ce sont les vrais joueurs du jeu, vus comme les
autres joueurs les voient (arme dans les mains, chapeau, couleurs).

## Voir ce que voit le joueur

```
GODOT=/chemin/vers/godot tools/preview_firstperson.sh
```

Écrit dans `tools/previews/` les images `fp_*.png` : chaque arme à la première personne (avec les bras), un
rechargement et un tir (flash de bouche, douille).

## Cartes

```
python3 tools/gen_textures.py                 # textures de sol / murs (assets/textures)
python3 tools/build_assets.py                 # modèles 3D (props, armes, personnage, chapeaux)
GODOT=/chemin/vers/godot tools/build_maps.sh  # assemble les scènes maps/*/map.tscn (tools/build_maps.gd)
GODOT=/chemin/vers/godot tools/preview_maps.sh # vignettes maps/*/preview.png + images de contrôle
```

`tools/build_maps.gd` décrit les 3 cartes fournies (positions des props, blocs, lumières, points d'apparition).
Les scènes produites sont des fichiers Godot normaux : on peut aussi les modifier directement dans l'éditeur
(attention : relancer `build_maps.sh` les réécrit).

## Voir l'interface

```
GODOT=/chemin/vers/godot tools/preview_ui.sh menu   # écran de démarrage (3 pages), paramètres
GODOT=/chemin/vers/godot tools/preview_ui.sh hud    # HUD en jeu : compte à rebours, combat, rechargement, fin de partie, pause
```

Écrit `ui_*.png` dans `tools/previews/` (le jeu tourne réellement, avec des joueurs fictifs pour remplir le HUD).
