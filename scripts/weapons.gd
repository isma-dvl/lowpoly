extends RefCounted
# Données des armes : statistiques + description des modèles low-poly (viewmodel).

const AR := 0
const SMG := 1
const SHOTGUN := 2
const SNIPER := 3
const PISTOL := 4

# Zones de dégâts (hauteur mesurée depuis les pieds du joueur)
const ZONE_HEAD := 0
const ZONE_TORSO := 1
const ZONE_LEGS := 2
const ZONE_MULT := [2.0, 1.0, 0.75]
const ZONE_NAMES := ["Tête", "Torse", "Jambes"]

static func zone_for(rel_y: float, height_scale: float = 1.0) -> int:
	var h := rel_y / maxf(height_scale, 0.1)
	if h >= 1.42:
		return ZONE_HEAD
	if h >= 0.85:
		return ZONE_TORSO
	return ZONE_LEGS

const PRIMARY_IDS := [0, 1, 2, 3]
# Course aux armes : arme à utiliser selon le niveau.
const GUN_GAME_ORDER := [4, 1, 2, 0, 3]

const ACCENTS := [
	Color(0.10, 0.62, 0.66), Color(0.85, 0.15, 0.18), Color(0.25, 0.75, 0.30),
	Color(0.62, 0.30, 0.85), Color(0.95, 0.75, 0.15), Color(0.92, 0.92, 0.95)
]
const ACCENT_NAMES := ["Turquoise", "Rouge", "Vert", "Violet", "Or", "Blanc"]
const MODEL_FILES := ["assault_rifle", "smg", "shotgun", "sniper", "pistol"]
const SHOT_SOUNDS := ["shot_ar", "shot_smg", "shot_shotgun", "shot_sniper", "shot_pistol"]
# Noms affichés des couvre-chefs (fichiers de assets/hats/). Un fichier inconnu s'affiche avec son nom de fichier.
const HAT_LABELS := {
	"helmet": "Casque", "cap": "Casquette", "crown": "Couronne", "top_hat": "Haut-de-forme",
	"cowboy": "Cowboy", "viking": "Viking", "party": "Chapeau de fête"
}
static func hat_label(file_name: String) -> String:
	return HAT_LABELS.get(file_name, file_name.replace("_", " ").capitalize())

const DATA := [
	{"name": "Fusil d'assaut", "damage": 25, "delay": 0.13, "mag": 30, "reserve": 120, "reload": 1.45,
		"pellets": 1, "spread": 0.010, "auto": true, "zoom": 0.0, "recoil": 1.0, "speed": 1.0, "flash": 1.0,
		"desc": "Polyvalent. Tir automatique, 4 balles pour éliminer."},
	{"name": "Pistolet-mitrailleur", "damage": 18, "delay": 0.075, "mag": 25, "reserve": 100, "reload": 1.2,
		"pellets": 1, "spread": 0.022, "auto": true, "zoom": 0.0, "recoil": 0.6, "speed": 1.08, "flash": 0.8,
		"desc": "Très rapide et mobile, mais dispersion plus large."},
	{"name": "Fusil à pompe", "damage": 14, "delay": 0.85, "mag": 6, "reserve": 30, "reload": 2.2,
		"pellets": 8, "spread": 0.065, "auto": false, "zoom": 0.0, "recoil": 2.0, "speed": 0.97, "flash": 1.5,
		"desc": "8 plombs par tir : dévastateur de près, faible de loin."},
	{"name": "Fusil de précision", "damage": 100, "delay": 1.4, "mag": 5, "reserve": 20, "reload": 2.4,
		"pellets": 1, "spread": 0.030, "auto": false, "zoom": 3.0, "recoil": 2.0, "speed": 0.9, "flash": 1.3,
		"desc": "Une balle suffit. Clic droit : lunette (précision parfaite)."},
	{"name": "Pistolet", "damage": 20, "delay": 0.22, "mag": 12, "reserve": 60, "reload": 1.1,
		"pellets": 1, "spread": 0.008, "auto": false, "zoom": 0.0, "recoil": 0.8, "speed": 1.0, "flash": 0.7,
		"desc": "Arme de poing, toujours disponible (touche 2)."}
]

# Chaque partie : [position, taille, clé de couleur]
# Clés : metal, dark, black, polymer, wood, accent
const MODELS := [
	{ # Fusil d'assaut
		"base": Vector3(0.26, -0.26, -0.45), "muzzle": Vector3(0, 0.03, -0.66),
		"left_hand": Vector3(0, -0.045, -0.30), "right_hand": Vector3(0, -0.115, 0.115),
		"mag_base": Vector3(0, -0.07, -0.06),
		"parts": [
			[Vector3(0, 0, 0), Vector3(0.085, 0.10, 0.34), "metal"],
			[Vector3(0, 0.062, 0.02), Vector3(0.06, 0.03, 0.30), "dark"],
			[Vector3(0, 0.025, -0.30), Vector3(0.07, 0.07, 0.28), "polymer"],
			[Vector3(0, 0.03, -0.50), Vector3(0.028, 0.028, 0.16), "black"],
			[Vector3(0, 0.03, -0.60), Vector3(0.05, 0.05, 0.05), "black"],
			[Vector3(0, 0.095, 0.08), Vector3(0.03, 0.04, 0.05), "black"],
			[Vector3(0, 0.09, -0.34), Vector3(0.012, 0.05, 0.012), "black"],
			[Vector3(0, -0.01, 0.30), Vector3(0.06, 0.12, 0.22), "polymer"],
			[Vector3(0, -0.13, 0.10), Vector3(0.05, 0.15, 0.07), "dark"],
			[Vector3(0.0445, 0, 0), Vector3(0.004, 0.025, 0.30), "accent"],
			[Vector3(-0.0445, 0, 0), Vector3(0.004, 0.025, 0.30), "accent"]
		],
		"mag": [
			[Vector3(0, -0.07, 0), Vector3(0.048, 0.17, 0.07), "black"],
			[Vector3(0, -0.16, 0), Vector3(0.052, 0.02, 0.075), "accent"]
		]
	},
	{ # Pistolet-mitrailleur
		"base": Vector3(0.25, -0.25, -0.42), "muzzle": Vector3(0, 0.025, -0.47),
		"left_hand": Vector3(0, -0.045, -0.20), "right_hand": Vector3(0, -0.105, 0.09),
		"mag_base": Vector3(0, -0.06, -0.04),
		"parts": [
			[Vector3(0, 0, 0), Vector3(0.08, 0.09, 0.26), "metal"],
			[Vector3(0, 0.055, 0.0), Vector3(0.05, 0.025, 0.22), "dark"],
			[Vector3(0, 0.02, -0.22), Vector3(0.06, 0.06, 0.18), "polymer"],
			[Vector3(0, 0.025, -0.36), Vector3(0.024, 0.024, 0.10), "black"],
			[Vector3(0, 0.025, -0.43), Vector3(0.04, 0.04, 0.04), "black"],
			[Vector3(0, -0.005, 0.20), Vector3(0.04, 0.08, 0.14), "polymer"],
			[Vector3(0, -0.12, 0.07), Vector3(0.05, 0.14, 0.065), "dark"],
			[Vector3(0, 0.08, 0.03), Vector3(0.03, 0.03, 0.05), "black"],
			[Vector3(0.041, 0, 0), Vector3(0.004, 0.02, 0.22), "accent"],
			[Vector3(-0.041, 0, 0), Vector3(0.004, 0.02, 0.22), "accent"]
		],
		"mag": [
			[Vector3(0, -0.09, 0), Vector3(0.04, 0.22, 0.055), "black"],
			[Vector3(0, -0.20, 0), Vector3(0.044, 0.02, 0.06), "accent"]
		]
	},
	{ # Fusil à pompe
		"base": Vector3(0.26, -0.26, -0.45), "muzzle": Vector3(0, 0.03, -0.72),
		"left_hand": Vector3(0, -0.045, -0.28), "right_hand": Vector3(0, -0.115, 0.11),
		"mag_base": Vector3(0, -0.07, 0.02),
		"parts": [
			[Vector3(0, 0, 0), Vector3(0.075, 0.095, 0.30), "metal"],
			[Vector3(0, -0.02, 0.30), Vector3(0.06, 0.12, 0.26), "wood"],
			[Vector3(0, 0.03, -0.38), Vector3(0.04, 0.04, 0.55), "dark"],
			[Vector3(0, -0.02, -0.36), Vector3(0.035, 0.035, 0.45), "metal"],
			[Vector3(0, -0.01, -0.28), Vector3(0.075, 0.075, 0.16), "wood"],
			[Vector3(0, 0.03, -0.68), Vector3(0.05, 0.05, 0.03), "black"],
			[Vector3(0, 0.07, -0.64), Vector3(0.012, 0.03, 0.012), "black"],
			[Vector3(0, -0.12, 0.10), Vector3(0.05, 0.14, 0.07), "wood"],
			[Vector3(0.039, 0.0, 0.0), Vector3(0.004, 0.03, 0.26), "accent"],
			[Vector3(-0.039, 0.0, 0.0), Vector3(0.004, 0.03, 0.26), "accent"]
		],
		"mag": [
			[Vector3(0, 0, 0), Vector3(0.04, 0.04, 0.07), "accent"]
		]
	},
	{ # Fusil de précision
		"base": Vector3(0.24, -0.27, -0.42), "muzzle": Vector3(0, 0.03, -0.80),
		"left_hand": Vector3(0, -0.045, -0.22), "right_hand": Vector3(0, -0.115, 0.125),
		"mag_base": Vector3(0, -0.07, -0.02),
		"parts": [
			[Vector3(0, 0, 0), Vector3(0.08, 0.10, 0.36), "dark"],
			[Vector3(0, 0.03, -0.45), Vector3(0.03, 0.03, 0.55), "black"],
			[Vector3(0, 0.03, -0.75), Vector3(0.05, 0.05, 0.07), "black"],
			[Vector3(0, -0.01, 0.30), Vector3(0.06, 0.14, 0.24), "polymer"],
			[Vector3(0, 0.105, -0.02), Vector3(0.05, 0.05, 0.30), "black"],
			[Vector3(0, 0.105, -0.19), Vector3(0.062, 0.062, 0.03), "accent"],
			[Vector3(0, 0.105, 0.14), Vector3(0.056, 0.056, 0.03), "accent"],
			[Vector3(0, 0.075, -0.10), Vector3(0.03, 0.03, 0.04), "metal"],
			[Vector3(0, 0.075, 0.08), Vector3(0.03, 0.03, 0.04), "metal"],
			[Vector3(0.07, 0.02, 0.08), Vector3(0.05, 0.02, 0.02), "metal"],
			[Vector3(0, -0.13, 0.12), Vector3(0.05, 0.15, 0.07), "dark"]
		],
		"mag": [
			[Vector3(0, -0.09, 0), Vector3(0.04, 0.10, 0.06), "black"]
		]
	},
	{ # Pistolet
		"base": Vector3(0.18, -0.20, -0.40), "muzzle": Vector3(0, 0.03, -0.17),
		"left_hand": Vector3(-0.035, -0.12, 0.08), "right_hand": Vector3(0, -0.085, 0.10),
		"mag_base": Vector3(0, -0.04, 0.09),
		"parts": [
			[Vector3(0, 0.03, -0.02), Vector3(0.04, 0.045, 0.22), "metal"],
			[Vector3(0, -0.01, 0.02), Vector3(0.038, 0.05, 0.20), "dark"],
			[Vector3(0, -0.085, 0.09), Vector3(0.04, 0.13, 0.06), "polymer"],
			[Vector3(0, 0.03, -0.14), Vector3(0.02, 0.02, 0.04), "black"],
			[Vector3(0, 0.058, 0.07), Vector3(0.012, 0.012, 0.02), "black"],
			[Vector3(0, 0.058, -0.10), Vector3(0.012, 0.012, 0.02), "black"],
			[Vector3(0.0215, 0.03, -0.02), Vector3(0.004, 0.02, 0.14), "accent"],
			[Vector3(-0.0215, 0.03, -0.02), Vector3(0.004, 0.02, 0.14), "accent"]
		],
		"mag": [
			[Vector3(0, -0.07, 0), Vector3(0.034, 0.08, 0.05), "black"]
		]
	}
]
