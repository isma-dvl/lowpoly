extends RefCounted
# Contrôleur du personnage 3D (assets/characters/soldier.glb) : animation procédurale
# (marche, course, glissade, saut, visée, recul, coup reçu, mort) et bras qui tiennent l'arme.
# Aucune animation n'est enregistrée dans le fichier : tout se règle ici.

const AssetsLib = preload("res://scripts/assets.gd")
const IK = preload("res://scripts/ik.gd")

const UPPER := 0.30   # longueur du bras / avant-bras (doit correspondre au modèle)
const LOWER := 0.30
const MODEL_PATH := "characters/soldier.glb"
const WEAPON_SCALE := 1.3   # armes agrandies vues de l'extérieur (style cartoon, lisible de loin)

var root: Node3D
var hips: Node3D
var torso: Node3D
var head: Node3D
var aim_rig: Node3D
var thigh_l: Node3D
var thigh_r: Node3D
var shin_l: Node3D
var shin_r: Node3D
var upper_l: Node3D
var upper_r: Node3D
var fore_l: Node3D
var fore_r: Node3D
var hand_l: Node3D
var hand_r: Node3D
var hat_attach: Node3D
var weapon_mount: Node3D

var hips_rest_y := 0.74
var mount_rest := Vector3(0.06, -0.20, -0.15)
var shoulder_l := Vector3.ZERO
var shoulder_r := Vector3.ZERO
var target_l := Vector3.ZERO
var target_r := Vector3.ZERO

var phase := 0.0
var time := 0.0
var move_blend := 0.0
var sprint_blend := 0.0
var slide_blend := 0.0
var air_blend := 0.0
var kick_amount := 0.0
var flinch_amount := 0.0
var death_amount := 0.0
var dead := false
var reload_hump := 0.0
var reload_hand_target := Vector3.ZERO

# Instancie le personnage et le colore. Renvoie null si le modèle est introuvable.
static func create(team_color: Color, accent: Color) -> RefCounted:
	var model := AssetsLib.load_model(MODEL_PATH)
	if model == null:
		return null
	var rig: RefCounted = load("res://scripts/character_rig.gd").new()
	rig.root = model
	rig.hips = AssetsLib.find_marker(model, "Hips")
	rig.torso = AssetsLib.find_marker(model, "Torso")
	rig.head = AssetsLib.find_marker(model, "Head")
	rig.aim_rig = AssetsLib.find_marker(model, "AimRig")
	rig.thigh_l = AssetsLib.find_marker(model, "ThighL")
	rig.thigh_r = AssetsLib.find_marker(model, "ThighR")
	rig.shin_l = AssetsLib.find_marker(model, "ShinL")
	rig.shin_r = AssetsLib.find_marker(model, "ShinR")
	rig.upper_l = AssetsLib.find_marker(model, "UpperArmL")
	rig.upper_r = AssetsLib.find_marker(model, "UpperArmR")
	rig.fore_l = AssetsLib.find_marker(model, "ForearmL")
	rig.fore_r = AssetsLib.find_marker(model, "ForearmR")
	rig.hand_l = AssetsLib.find_marker(model, "HandL")
	rig.hand_r = AssetsLib.find_marker(model, "HandR")
	rig.hat_attach = AssetsLib.find_marker(model, "HatAttach")
	rig.weapon_mount = AssetsLib.find_marker(model, "WeaponMount")
	for node in [rig.hips, rig.torso, rig.head, rig.aim_rig, rig.thigh_l, rig.thigh_r, rig.shin_l, rig.shin_r,
			rig.upper_l, rig.upper_r, rig.fore_l, rig.fore_r, rig.hand_l, rig.hand_r, rig.hat_attach]:
		if node == null:
			push_warning("Modèle de personnage incomplet : un noeud est manquant.")
			model.queue_free()
			return null
	rig.hips_rest_y = rig.hips.position.y
	rig.shoulder_l = rig.upper_l.position
	rig.shoulder_r = rig.upper_r.position
	if rig.weapon_mount != null:
		rig.mount_rest = rig.weapon_mount.position
	rig.recolor(team_color, accent)
	return rig

func recolor(team_color: Color, accent: Color) -> void:
	AssetsLib.recolor(root, "outfit", team_color)
	AssetsLib.recolor(root, "outfit_dark", team_color.darkened(0.42))
	AssetsLib.recolor(root, "accent", accent)

func set_meshes_visible(value: bool) -> void:
	for mesh_instance in AssetsLib.meshes_of(root):
		mesh_instance.visible = value

# Place l'arme tenue (son noeud racine) et calcule où doivent aller les mains
# (positions des points d'accroche LeftHand / RightHand de l'arme, dans le repère de l'arme).
func attach_weapon(weapon_root: Node3D, left_local: Vector3, right_local: Vector3) -> void:
	var mount := mount_rest
	var left_scaled := left_local * WEAPON_SCALE
	var right_scaled := right_local * WEAPON_SCALE
	# Si la main gauche est trop loin pour être atteinte, on rapproche l'arme du corps.
	var shift := 0.0
	while (mount + left_scaled - shoulder_l).length() > (UPPER + LOWER) * 0.97 and shift < 0.30:
		mount.z += 0.01
		shift += 0.01
	weapon_root.position = mount
	weapon_root.rotation = Vector3.ZERO
	weapon_root.scale = Vector3.ONE * WEAPON_SCALE
	target_l = mount + left_scaled
	target_r = mount + right_scaled

func kick() -> void:
	kick_amount = 1.0

func flinch() -> void:
	flinch_amount = 1.0

func die() -> void:
	dead = true

func revive() -> void:
	dead = false
	death_amount = 0.0
	root.rotation = Vector3.ZERO
	root.position = Vector3.ZERO
	flinch_amount = 0.0

func update(delta: float, speed: float, walk_speed: float, sprint_speed: float, sliding: bool, airborne: bool, aim_pitch: float) -> void:
	time += delta
	var blend := minf(1.0, delta * 9.0)
	var moving := clampf(speed / maxf(walk_speed, 0.1), 0.0, 1.0) if not dead else 0.0
	var sprinting := clampf((speed - walk_speed) / maxf(sprint_speed - walk_speed, 0.1), 0.0, 1.0) if not dead else 0.0
	move_blend = lerpf(move_blend, moving, blend)
	sprint_blend = lerpf(sprint_blend, sprinting, blend)
	slide_blend = lerpf(slide_blend, 1.0 if (sliding and not dead) else 0.0, minf(1.0, delta * 10.0))
	air_blend = lerpf(air_blend, 1.0 if (airborne and not dead and not sliding) else 0.0, minf(1.0, delta * 12.0))
	kick_amount = maxf(0.0, kick_amount - delta * 6.0)
	flinch_amount = maxf(0.0, flinch_amount - delta * 5.0)
	death_amount = minf(1.0, death_amount + delta * 2.2) if dead else 0.0
	phase += delta * (9.0 + speed * 0.95)

	var swing := sin(phase)
	var amplitude := lerpf(0.0, 0.62, move_blend) * (1.0 + 0.35 * sprint_blend) * (1.0 - air_blend) * (1.0 - slide_blend)
	var rest_blend := 1.0 - slide_blend - air_blend * (1.0 - slide_blend)

	# --- jambes
	var knee_l := maxf(0.0, sin(phase + 1.3)) * 0.95 * move_blend
	var knee_r := maxf(0.0, sin(phase + 1.3 + PI)) * 0.95 * move_blend
	thigh_l.rotation.x = lerpf(swing * amplitude, 1.25, slide_blend) + air_blend * 0.55 * (1.0 - slide_blend) + death_amount * 0.25
	thigh_r.rotation.x = lerpf(-swing * amplitude, 1.05, slide_blend) - air_blend * 0.20 * (1.0 - slide_blend) + death_amount * 0.10
	shin_l.rotation.x = -(knee_l * (1.0 - slide_blend) * (1.0 - air_blend) + air_blend * 0.85 + slide_blend * 0.15 + death_amount * 0.3)
	shin_r.rotation.x = -(knee_r * (1.0 - slide_blend) * (1.0 - air_blend) + air_blend * 0.55 + slide_blend * 0.55 + death_amount * 0.2)

	# --- bassin et torse
	hips.position.y = hips_rest_y + abs(swing) * 0.035 * move_blend * rest_blend - slide_blend * 0.36 - air_blend * 0.04
	var breathe := sin(time * 2.2) * 0.012
	torso.scale = Vector3(1.0, 1.0 + breathe, 1.0)
	torso.rotation.x = -(0.10 * sprint_blend + 0.04 * move_blend) + slide_blend * 0.55 + flinch_amount * 0.30 + death_amount * 0.2
	torso.rotation.y = sin(phase) * 0.07 * move_blend * rest_blend
	torso.rotation.z = sin(phase) * 0.025 * move_blend * rest_blend

	# --- tête : suit la visée
	var pitch := clampf(aim_pitch, -1.35, 1.35)
	head.rotation.x = clampf(pitch * 0.8 - torso.rotation.x * 0.6, -1.0, 1.0)
	head.position.y = 0.52 + breathe * 0.5

	# --- bras et arme : visent dans la direction de la caméra
	aim_rig.rotation.x = pitch * 0.9 - torso.rotation.x - 0.45 * sprint_blend - slide_blend * 0.2 + kick_amount * 0.12 - reload_hump * 0.30
	aim_rig.position.z = kick_amount * 0.05
	var left_goal := target_l.lerp(reload_hand_target, reload_hump) if reload_hump > 0.0 else target_l
	var right_goal := target_r
	if dead:
		# bras ballants
		left_goal = shoulder_l + Vector3(-0.12, -0.55, 0.05)
		right_goal = shoulder_r + Vector3(0.12, -0.55, 0.05)
	IK.solve_arm(upper_l, fore_l, hand_l, shoulder_l, left_goal, Vector3(-0.55, -1.0, 0.35), UPPER, LOWER)
	IK.solve_arm(upper_r, fore_r, hand_r, shoulder_r, right_goal, Vector3(0.55, -1.0, 0.35), UPPER, LOWER)

	# --- chute à la mort : on bascule en arrière autour des pieds
	root.rotation.x = ease(death_amount, 0.35) * 1.50
	root.position.y = ease(death_amount, 0.35) * 0.14
