# Low Poly FPS — Godot 4

Prototype jouable de FPS 3D multijoueur (PC) avec :
- serveur/hôte ENet et connexion client par adresse IP ;
- déplacement ZQSD/WASD, sprint, saut et souris ;
- arme low-poly visible, tir hitscan, chargeur et rechargement ;
- dégâts, éliminations et réapparition ;
- arène 3D générée par code.

## Version
Prévu pour Godot 4.3 ou plus récent (GDScript 2).

## Lancer le jeu
1. Décompresse `LowPolyFPS_Godot4.zip`.
2. Ouvre Godot.
3. Clique sur **Importer** et sélectionne le `project.godot`.
4. Lance le projet avec F6/F5.

## Tester le multijoueur sur un seul PC
1. Lance une première instance du jeu et clique **CRÉER UNE PARTIE**.
2. Lance une deuxième instance du jeu (depuis l'éditeur : menu Exécuter > Lancer une deuxième instance, ou lance l'exécutable exporté une deuxième fois).
3. Dans la deuxième instance, laisse `127.0.0.1` et clique **REJOINDRE**.

## Étape 1 des corrections (fait)
- **Tir au bout du canon** : la traînée de balle part exactement du flash de bouche, après application du recul (bug d'étirement de la traînée corrigé).
- **Dégâts par zone** : tête x2, torse x1, jambes x0,75, calculés par le serveur. Marqueur de touche doré et son aigu sur une tête, étoile dans le fil des éliminations. Les chapeaux sont purement cosmétiques.
- **Glissade** (C ou Ctrl en courant) : accélération puis ralentissement, caméra et corps abaissés (la hitbox et les zones de dégâts suivent), saut possible pour l'interrompre, délai avant la suivante. Visible par les autres joueurs.

## Étape 2 : fondations des assets 3D (fait)
- Dossier `assets/` (armes, couvre-chefs, décor, personnages, cartes) au format **.glb**, voir `assets/README.md`.
- `scripts/assets.gd` : chargeur de modèles (projet + dossier `mods` ajouté par le joueur), points d'accroche par nom, recoloration par nom de matériau (`accent`).
- `tools/` : création de modèles en Python sans dépendance (`lowpoly.py`, `build_assets.py`), et planches d'aperçu rendues par Godot (`preview.sh`). Voir `tools/README.md`.
- 4 modèles d'essai : fusil d'assaut (avec chargeur, mains, bouche du canon), caisse, baril, casque. Pas encore utilisés dans le jeu : l'étape 3 (personnage) et l'étape 4 (armes) les branchent.

## Étape 3 : personnage 3D cartoon (fait)
- **Personnage** `assets/characters/soldier.glb` : grosse tête, lunettes, sac à dos, tenue aux couleurs de l'équipe. Animé par code (`scripts/character_rig.gd`) : marche, course, sprint, saut, glissade, visée haut/bas, recul de l'arme, coup reçu, chute à la mort. Les bras tiennent l'arme (calcul du coude).
- **Armes vues par les autres** : l'arme est dans les mains du personnage (flash, traînée et son partent de son canon).
- **Zones de dégâts alignées sur le corps** : tête, torse et jambes sont des formes de collision attachées aux os ; elles suivent l'animation. Le serveur vérifie la zone avec son propre tir de contrôle.
- **7 chapeaux en vrais modèles 3D** (casque, casquette, couronne, haut-de-forme, cowboy, viking, chapeau de fête) : un fichier `.glb` par chapeau dans `assets/hats/`, liste du menu construite automatiquement, donc ajouter un chapeau = déposer un fichier (ou dans le dossier `mods`). Purement cosmétiques.
- Le personnage de secours (capsule) s'affiche si le fichier du personnage est absent.

## Étape 4 : armes en modèles 3D (fait)
- **5 armes** en fichiers `.glb` (`assets/weapons/`) : fusil d'assaut, pistolet-mitrailleur à silencieux, fusil à pompe (crosse en bois, pompe, cartouches), fusil de précision (lunette en verre, culasse, bipied), pistolet. Chacune a ses points d'accroche (`Muzzle`, `LeftHand`, `RightHand`, `EjectPoint`) et son chargeur (`Magazine`).
- **Bras à la première personne** (`fp_arms.glb`) : manches aux couleurs de l'équipe et gants ; les mains suivent l'arme même quand elle bouge, et la main gauche va chercher le chargeur au rechargement.
- **Vu par les autres joueurs** : l'arme (agrandie de 30 %) est dans les mains du personnage ; le **rechargement** et le **changement d'arme** sont maintenant visibles (chargeur qui sort, main gauche qui le suit, arme qui s'incline).
- **Douilles** éjectées à chaque tir (laiton, rouge pour le fusil à pompe).
- Si un fichier d'arme est absent, le jeu retombe sur l'ancienne version faite de boîtes.

## Étape 5 : système de cartes (fait)
- **Une carte = une scène Godot** (`maps/<nom>/map.tscn`), détectée automatiquement : le menu liste toutes les cartes avec leur description et une **vignette**. Voir `maps/README.md`.
- **3 cartes refaites avec des props 3D** : Arène (conteneurs, murets, sacs de sable), Entrepôt de nuit (étagères garnies, conteneurs, palettes, lampes suspendues avec leurs lumières), Ruines (plateforme à rampes, murs écroulés, colonnes, rochers). 19 modèles de props dans `assets/props/` et 5 textures générées.
- **Ajouter une carte sans toucher au jeu** : un `map.glb` (+ `map.json`) dans `mods/maps/<nom>/` suffit ; elle apparaît dans le menu. En réseau, tous les joueurs doivent avoir la carte, sinon le joueur concerné est renvoyé au menu avec un message clair.
- **Collisions décrites dans les modèles** (`ColBox`, `ColCyl`, `ColNone`) : un prop déplacé ou tourné garde sa collision.
- Les points d'apparition sont lus dans la scène (`Spawn_A_1` à `Spawn_B_5`), et non plus calculés par le code.

## Étape 6 : HUD et écran de démarrage (fait)
- **Thème visuel commun** (`scripts/ui_theme.gd`) : police Rajdhani (licence libre OFL, dans `assets/fonts/`), panneaux sombres, turquoise du jeu, boutons principal / secondaire / navigation / danger, champs, listes déroulantes, curseurs, cases à cocher. Il s'applique au menu, au HUD, à la pause et aux paramètres.
- **Écran de démarrage** : titre, onglets JOUER / PERSONNALISER / PROFIL, accès aux paramètres, et un **décor 3D vivant** : la carte choisie en arrière-plan et **ton personnage** (arme, chapeau, couleur) qui tourne lentement. Dans PERSONNALISER, l'aperçu change en direct. Vignette de chaque carte, pastilles de couleur, statistiques en cartes.
- **HUD en jeu** (`scripts/hud.gd`) : bandeau de score aux couleurs des équipes avec chrono et objectif ; **santé** avec barre qui passe du vert à l'orange puis au rouge ; **munitions** avec nom de l'arme, barre de rechargement, alerte « RECHARGER [R] » ; **viseur dynamique** qui s'écarte quand on bouge, saute ou tire, et marqueur de touche en croix (or pour une tête) ; **radar** des coéquipiers ; **indicateur de direction des dégâts** (arcs rouges) et vignette rouge ; **fil d'éliminations** stylé (arme, étiquette TÊTE) ; messages centraux animés (compte à rebours, victoire).
- Les captures `tools/previews/ui_*.png` montrent chaque écran.

## Jouer en réseau local
- L'hôte clique sur **CRÉER UNE PARTIE**.
- Les autres joueurs saisissent l'adresse IPv4 locale de l'hôte et cliquent sur **REJOINDRE**.
- Le port UDP `2456` doit être autorisé dans le pare-feu de l'hôte.

## Contrôles
- ZQSD / WASD : déplacement
- Souris : regarder
- Clic gauche : tirer
- R : recharger
- Espace : sauter
- Shift : courir
- C ou Ctrl : glissade (en courant)
- Clic droit : lunette (fusil de précision)
- 1 / 2 / molette : changer d'arme
- Tab (maintenu) : tableau des scores
- Échap : menu pause (Reprendre, Paramètres, Retour au menu, Quitter)
- F11 : plein écran

## Phase 2 — Graphismes (fait)
- arme low-poly détaillée (chargeur, organes de visée, finitions) avec mains gantées et manches ;
- animations : balancement à la marche, inclinaison au sprint, recul, inertie souris, réaction à l'atterrissage, rechargement (chargeur qui sort/rentre) ;
- effets de tir : flash de bouche avec lumière, traînée de balle, étincelles, impacts de balles sur les murs, éclaboussures sur les joueurs, visibles aussi par les autres joueurs ;
- retours : croix de visée dynamique, marqueur de touche, flash rouge quand on subit des dégâts ;
- textures générées par code (sol, murs, caisses) et ciel procédural, sans fichier externe.

## Phase 3 — Multijoueur (fait)
- **Équipes** BLEU / ORANGE, équilibrées automatiquement ; pseudo saisi dans le menu ; pas de tir ami.
- **Manches** : échauffement (réapparition libre) tant qu'il manque un adversaire, puis départ automatique 5 s après que chaque équipe a un joueur. Chaque manche : 4 s de préparation (joueurs figés), 120 s de combat, élimination définitive jusqu'à la manche suivante. La manche est gagnée quand l'équipe adverse est éliminée (ou au plus de survivants à la fin du temps). Premier à 5 manches gagne ; la partie repart ensuite en échauffement.
- **Tableau des scores** (Tab, ou automatique en fin de partie) : kills, morts, joueurs éliminés en gris. Fil des éliminations en haut à droite, score des équipes et chrono en haut.
- **Synchronisation renforcée** : le serveur décide de tout (vie, éliminations, manches). Chaque tir est validé côté serveur : cadence maximale, équipe, distance du point d'impact à la cible, ligne de vue sans décor. Les déplacements sont vérifiés (vitesse maximale, pas de téléportation) et le serveur replace un client fautif. Positions envoyées à 30 Hz en mode « unreliable ordered », sans envoi vers un client qui n'a pas fini de charger. Un joueur qui arrive reçoit l'état complet (équipes, scores, manche). Un joueur qui part est retiré proprement ; si une équipe se vide, retour à l'échauffement. Un client qui perd le serveur revient au menu.

## Phase 4 — Contenu (fait)
- **3 cartes** : Arène (symétrique), Entrepôt de nuit (étagères, conteneurs, néons), Ruines (plateforme centrale avec rampes). Le créateur de la partie choisit la carte, les clients la reçoivent automatiquement.
- **5 armes** : fusil d'assaut, pistolet-mitrailleur, fusil à pompe (8 plombs), fusil de précision (clic droit : lunette), pistolet. Chaque arme a son modèle, ses statistiques, sa cadence, sa dispersion, son recul et son rechargement. Tir automatique en maintenant le clic. Touches 1 / 2 ou molette pour changer d'arme.
- **3 modes** : Élimination (manches), Match à mort par équipes (30 éliminations ou 10 min, réapparition après 3 s), Course aux armes (chaque élimination change ton arme, 5 niveaux).
- **Personnalisation** (onglet du menu) : arme principale, couleur d'arme/couvre-chef, couvre-chef (casque, casquette, couronne), visibles par les autres joueurs.
- Le serveur vérifie l'arme utilisée, les plombs touchés et la cadence de chaque tir.
- Données dans `scripts/weapons.gd` et `scripts/maps.gd` : ajouter une arme ou une carte revient à ajouter une entrée.

## Phase 5 — Finalisation (fait)
- **Sons** : 19 effets synthétisés par code (aucun fichier audio) : un tir différent par arme, rechargement, changement d'arme, clic à vide, impacts, pas, atterrissage, dégâts subis, marqueur de touche, mort, compte à rebours, début de manche, jingles de victoire/défaite. Les tirs, impacts et pas des autres joueurs sont en 3D (on les entend venir de leur direction).
- **Paramètres** (menu ou pause) : volume, sensibilité de la souris, champ de vision, qualité graphique (Bas / Moyen / Élevé : résolution 3D, anticrénelage, ombres), limite d'images par seconde, plein écran, synchronisation verticale, affichage des FPS et du ping.
- **Sauvegardes** (`user://lowpoly_fps.cfg`, sous Windows `%APPDATA%\Godot\app_userdata\Low Poly FPS\`) : paramètres, pseudo, dernière adresse IP, personnalisation, carte et mode choisis, statistiques (éliminations, morts, ratio, parties, victoires, temps de jeu, visibles dans l'onglet PROFIL).
- **Menu pause** en jeu (la partie continue pour les autres) avec retour au menu et sortie du jeu.
- **Optimisation** : matériaux et maillages partagés pour les effets, 60 impacts de balles maximum, traînées sans transparence, position réseau envoyée seulement quand elle change (battement toutes les 0,5 s), calculs de l'interface réduits, limite de FPS et résolution 3D réglables.
- **Export Windows** : le projet contient `export_presets.cfg`. Dans Godot : Projet > Exporter > « Windows Desktop » > Exporter le projet (modèles d'export à installer via Éditeur > Gérer les modèles d'export). Le fichier `.exe` est autonome (données intégrées).

## Jouer en réseau
- L'hôte clique sur CRÉER UNE PARTIE ; les autres saisissent son adresse IP puis REJOINDRE.
- Port à ouvrir : **UDP 2456** (redirection de port sur la box pour jouer par Internet ; sur un réseau local il suffit d'autoriser le jeu dans le pare-feu Windows quand il le demande).

## Jouer en ligne via Render (WSS)
- Le `Dockerfile` exporte le jeu en serveur Linux dédié avec les ressources intégrées, puis démarre ce binaire avec le port `PORT` fourni par Render. Render termine le TLS public ; le serveur Godot écoute en WebSocket non chiffré derrière le proxy avec `--proxy-tls`.
- Sur Render, crée un **Web Service** relié au dépôt, choisis **Docker** comme environnement et garde le `Dockerfile` à la racine. Render construit et déploie le serveur.
- Dans **Environment**, tu peux définir `MAP` (`arena`, `warehouse` ou `ruins`) et `MODE` (`0` Élimination, `1` Match à mort, `2` Course aux armes) pour choisir les réglages au démarrage. `PORT` est fourni automatiquement par Render.
- Pour activer l'administration en jeu, définis un mot de passe fort dans la variable Render `ADMIN_PASSWORD`, puis redéploie une fois. Ensuite, ouvre la pause (`Échap`), choisis **CONFIGURER LE SERVEUR**, authentifie-toi puis applique la nouvelle configuration sans autre redéploiement. Chaque changement réinitialise immédiatement la partie pour tous les joueurs. Les cartes choisies doivent être disponibles chez le serveur et les joueurs.
- Après le déploiement, le jeu propose par défaut `https://lowpoly.onrender.com` et convertit cette adresse en WSS à la connexion. Les joueurs peuvent aussi saisir directement une URL `wss://`. Utilise une seule instance : l'état des parties est gardé en mémoire sur le serveur.
- Les connexions ENet/UDP locales et le bouton **CRÉER LA PARTIE** restent disponibles. Le serveur Render fait autorité sur la partie ; le rendu 3D reste effectué par chaque client. Les redéploiements ou redémarrages du service interrompent les parties en cours.

## Limites de cette première version
C'est une base multijoueur jouable, pas encore un jeu commercial final :
- pas de matchmaking Internet ni de traversée NAT automatique ;
- pas encore de sons, animations de bras, modèles d'armes externes ou plusieurs cartes ;
- le système réseau et les dégâts devront être renforcés avant une mise en ligne publique.
