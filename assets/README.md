# Assets 3D du jeu

Tous les modèles sont des fichiers **.glb** (glTF binaire), un format ouvert que Godot, Blender
et la plupart des outils 3D (et les packs gratuits) savent lire et écrire.

```
assets/
  weapons/      armes tenues en main        (ex. assault_rifle.glb)
  hats/         couvre-chefs cosmétiques    (ex. helmet.glb)
  props/        objets de décor             (ex. crate.glb, barrel.glb)
  characters/   personnages                 (étape suivante)
  maps/         cartes                      (étape suivante)
```

## Conventions (à respecter pour que le jeu comprenne un modèle)

- **1 unité = 1 mètre**, **Y vers le haut**, l'**avant** de l'objet est **-Z** (convention Godot).
- Le noeud racine porte le nom du modèle. Chaque pièce est un noeud nommé.
- **Matériaux nommés** : le jeu recolore un matériau par son nom. Le matériau **`accent`** est
  celui que le joueur peut personnaliser (couleur d'arme / de couvre-chef).
- **Points d'accroche** : noeuds vides (Node3D / « Empty » dans Blender) à placer :
  - armes : `Muzzle` (bout du canon), `LeftHand`, `RightHand`, `EjectPoint` ; le groupe `Magazine`
    (chargeur) est animé pendant le rechargement ;
  - couvre-chefs : `Attach` (point de pose sur la tête) ;
  - décor : aucun obligatoire.
- Style visé : low-poly, facettes plates, peu de matériaux (5 maximum par arme).

## Ajouter ou remplacer un modèle

1. **Dans le projet** : déposer le `.glb` dans le bon dossier ; Godot l'importe tout seul.
2. **Sans toucher au jeu, même exporté** : déposer le `.glb` dans le dossier `mods`, avec le même
   sous-dossier (ex. `mods/hats/ma_casquette.glb`). Un fichier du dossier `mods` **remplace** celui du projet
   s'il porte le même nom, et un nouveau nom s'ajoute à la liste. Emplacement du dossier :
   - Windows : `%APPDATA%\Godot\app_userdata\Low Poly FPS\mods\`
   - Linux : `~/.local/share/godot/app_userdata/Low Poly FPS/mods/`
3. **Depuis Blender** : Fichier > Exporter > glTF 2.0 (.glb), cocher « +Y Up », appliquer les
   modificateurs, nommer les matériaux et les empties comme ci-dessus.

## Modèles générés par code

Les modèles actuels sont produits par les scripts de `tools/models/` (voir `tools/README.md`) :
on peut donc les modifier en changeant le script puis en relançant `python3 tools/build_assets.py`,
ou les retoucher directement dans Blender / Godot : le fichier `.glb` reste un fichier normal.

## Personnage et couvre-chefs

- **Personnage** : `characters/soldier.glb` (style cartoon, ~1,77 m). Le jeu l'anime par code
  (`scripts/character_rig.gd`) à partir des noms de noeuds : `Hips`, `ThighL/R`, `ShinL/R`, `Torso`, `Head`,
  `HatAttach`, `AimRig`, `UpperArmL/R`, `ForearmL/R`, `HandL/R`, `WeaponMount`. Les matériaux `outfit` et
  `outfit_dark` prennent la couleur de l'équipe, `accent` la couleur choisie par le joueur.
  Pour changer l'apparence, on peut remplacer le fichier à condition de **garder ces noms de noeuds**.
- **Couvre-chefs** : un `.glb` par chapeau dans `hats/`, origine à la base du chapeau (là où il touche la
  tête), avant = -Z, matériau `accent` recolorable. Ils apparaissent tout seuls dans le menu de personnalisation
  (nom affiché = nom de fichier, ou le nom français défini dans `scripts/weapons.gd`, `HAT_LABELS`).
- **Zones de dégâts** : trois formes de collision (tête, torse, jambes) sont attachées aux os du personnage, donc
  elles suivent la course, la glissade et la chute. Voir `_build_hitboxes()` dans `scripts/player.gd`.

## Armes (étape 4)

Une arme = un fichier de `weapons/` dont le nom est listé dans `scripts/weapons.gd` (`MODEL_FILES`). Origine au centre
du boîtier, avant = -Z. Noeuds attendus :
- `Muzzle` : bout du canon (flash, lumière, point de départ des traînées) ;
- `LeftHand`, `RightHand` : où se posent les mains gantées (les bras suivent par calcul de coude) ;
- `EjectPoint` : où part la douille ;
- groupe `Magazine` : le chargeur (animé pendant le rechargement, la main gauche le suit) ;
- matériau `accent` : recolorable par le joueur.
Si un fichier d'arme manque, le jeu utilise une version de secours faite de boîtes (`WeaponDB.MODELS`).

`weapons/fp_arms.glb` : les bras vus à la première personne (manches aux couleurs de l'équipe). Noeuds `UpperArmL/R`,
`ForearmL/R`, `HandL/R`, longueurs 0,40 m + 0,40 m.

## Props de décor et collisions (étape 5)

Les props de `props/` se posent dans une carte (`maps/README.md`). Leur collision est décrite **dans le modèle** par des
noeuds vides à placer dans le fichier :
- `ColBox`, `ColBox2`... : boîte de collision ; **l'échelle du noeud = les dimensions en mètres**, sa position = le centre ;
- `ColCyl` : cylindre vertical ; échelle x = diamètre, échelle y = hauteur ;
- `ColNone` : le prop n'a aucune collision (lampes suspendues...) ;
- sans aucun de ces noeuds : une boîte englobante est calculée.
Quand un prop est tourné ou agrandi dans une carte, sa collision suit. Dans `tools/lowpoly.py` :
`m.collision_box(pos, size)`, `m.collision_cylinder(pos, diametre, hauteur)`, `m.no_collision()`.

Les textures des sols et murs sont dans `textures/` (générées par `tools/gen_textures.py`, teintées par la carte).
