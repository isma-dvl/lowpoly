# Cartes

Une carte du jeu = **une scène Godot** `maps/<nom>/map.tscn`, détectée automatiquement (menu « Carte »).
Les 3 cartes fournies sont construites à partir des modèles 3D de `assets/props/` et se modifient comme n'importe
quelle scène Godot : on ouvre `map.tscn`, on déplace / duplique / supprime des props, on ajoute des blocs, on
relance le jeu.

## Structure d'une carte

```
Map (Node3D)                  metadata : map_name, map_description  (nom et texte affichés dans le menu)
├─ Environment (WorldEnvironment)   ciel, lumière ambiante
├─ Sun (DirectionalLight3D)         soleil (les ombres suivent le réglage de qualité)
├─ Blocks                      sol, murs, plateformes, rampes : StaticBody3D + MeshInstance3D + CollisionShape3D
├─ Props                       instances de modèles .glb (caisses, conteneurs...) : la collision vient du modèle
├─ Lights                      OmniLight3D éventuelles
└─ Spawns                      Marker3D "Spawn_A_1" à "Spawn_A_5" (équipe bleue) et "Spawn_B_1" à "Spawn_B_5" (équipe orange)
```

- **Points d'apparition** : le Marker3D indique la position (les pieds) et la direction (l'avant du marqueur = -Z, comme
  un personnage). 5 par équipe (jusqu'à 10 joueurs).
- **Props** : tout ce qui est enfant de `Props` reçoit une collision automatiquement, à partir des marqueurs du modèle
  (`ColBox`, `ColCyl`, `ColNone` : voir `assets/README.md`), ou une boîte englobante à défaut.
- **Sol et murs** : une seule couche de collision (couche 1), les balles et les joueurs s'y arrêtent.
- Gabarit de jeu : un joueur mesure 1,77 m, saute 0,75 m, une pente jusqu'à 45° se monte à pied. Un couvert « à hauteur
  de poitrine » fait 1,6 m.

## Créer une carte dans Godot

1. Dupliquer le dossier `maps/arena` (par exemple en `maps/ma_carte`) et ouvrir `map.tscn`.
2. Changer les métadonnées de la racine (`map_name`, `map_description`), déplacer les props, glisser d'autres
   modèles de `assets/props/` dans `Props`, ajuster les blocs.
3. Vérifier que les 10 `Spawn_*` sont posés sur le sol et tournés vers l'adversaire.
4. Facultatif : `maps/ma_carte/preview.png` (640 x 360) s'affiche comme vignette dans le menu.

Les cartes de `res://maps` sont embarquées à l'export. Pour les régénérer depuis les scripts :
`python3 tools/gen_textures.py`, `python3 tools/build_assets.py`, puis `tools/build_maps.sh` (voir `tools/README.md`).

## Ajouter une carte sans modifier le jeu (même exporté)

Déposer un dossier dans **`mods/maps/<nom>/`** (voir l'emplacement du dossier `mods` dans `assets/README.md`) contenant :

- `map.glb` : la carte entière (exportée de Blender ou d'un autre outil, `+Y Up`). Tous les objets ont leur collision
  (maillage exact) sauf ceux dont le nom commence par `NoCol`. Les points d'apparition sont des **objets vides** nommés
  `Spawn_A_1` ... `Spawn_B_5` (avant = -Z). Sans ciel dans le fichier, un ciel de jour par défaut est ajouté.
- `map.json` (facultatif) :
  ```json
  { "name": "Ma carte", "description": "Texte du menu.",
    "sky_top": [0.1, 0.2, 0.4], "sky_horizon": [0.55, 0.68, 0.8], "ground": [0.1, 0.12, 0.15],
    "ambient": [0.6, 0.7, 0.85], "ambient_energy": 0.65, "sun_energy": 1.3 }
  ```
- `preview.png` (facultatif) : vignette du menu.

**Jouer en réseau avec une carte ajoutée** : chaque joueur doit avoir le même dossier `mods/maps/<nom>/`. Sinon le
joueur qui n'a pas la carte est renvoyé au menu avec un message « Carte introuvable chez toi ». Un dossier de `mods`
qui porte le même nom qu'une carte du jeu la remplace.
