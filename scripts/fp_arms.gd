extends RefCounted
# Bras vus à la première personne (assets/weapons/fp_arms.glb) : les mains suivent les points
# d'accroche LeftHand / RightHand de l'arme tenue, quelles que soient les animations de l'arme.

const AssetsLib = preload("res://scripts/assets.gd")
const IK = preload("res://scripts/ik.gd")
const MODEL_PATH := "weapons/fp_arms.glb"
const UPPER := 0.40
const LOWER := 0.40

var root: Node3D
var camera: Camera3D
var upper_l: Node3D
var upper_r: Node3D
var fore_l: Node3D
var fore_r: Node3D
var hand_l: Node3D
var hand_r: Node3D
var shoulder_l := Vector3.ZERO
var shoulder_r := Vector3.ZERO

static func create(cam: Camera3D, team_color: Color) -> RefCounted:
	var model := AssetsLib.load_model(MODEL_PATH)
	if model == null:
		return null
	var arms: RefCounted = load("res://scripts/fp_arms.gd").new()
	arms.root = model
	arms.camera = cam
	arms.upper_l = AssetsLib.find_marker(model, "UpperArmL")
	arms.upper_r = AssetsLib.find_marker(model, "UpperArmR")
	arms.fore_l = AssetsLib.find_marker(model, "ForearmL")
	arms.fore_r = AssetsLib.find_marker(model, "ForearmR")
	arms.hand_l = AssetsLib.find_marker(model, "HandL")
	arms.hand_r = AssetsLib.find_marker(model, "HandR")
	for node in [arms.upper_l, arms.upper_r, arms.fore_l, arms.fore_r, arms.hand_l, arms.hand_r]:
		if node == null:
			push_warning("Modèle de bras incomplet.")
			model.queue_free()
			return null
	arms.shoulder_l = arms.upper_l.position
	arms.shoulder_r = arms.upper_r.position
	cam.add_child(model)
	AssetsLib.disable_shadows(model)
	arms.recolor(team_color)
	return arms

func recolor(team_color: Color) -> void:
	AssetsLib.recolor(root, "outfit", team_color)
	AssetsLib.recolor(root, "outfit_dark", team_color.darkened(0.42))

# À appeler chaque image, après la mise à jour de la pose de l'arme.
func update(weapon_root: Node3D, left_marker: Node3D, right_marker: Node3D, mag_node: Node3D, reload_hump: float, arms_visible: bool) -> void:
	root.visible = arms_visible
	if not arms_visible or left_marker == null or right_marker == null:
		return
	var left_target := camera.to_local(left_marker.global_position)
	var right_target := camera.to_local(right_marker.global_position)
	if reload_hump > 0.0 and mag_node != null:
		# Pendant le rechargement, la main gauche va chercher le chargeur.
		var mag_point := camera.to_local(mag_node.global_position + weapon_root.global_transform.basis.y * -0.07)
		left_target = left_target.lerp(mag_point, reload_hump)
	IK.solve_arm(upper_l, fore_l, hand_l, shoulder_l, left_target, Vector3(-0.7, -1.0, 0.2), UPPER, LOWER)
	IK.solve_arm(upper_r, fore_r, hand_r, shoulder_r, right_target, Vector3(0.7, -1.0, 0.2), UPPER, LOWER)
	# Les gants s'alignent sur l'arme.
	var weapon_basis := camera.global_transform.basis.inverse() * weapon_root.global_transform.basis
	hand_l.basis = weapon_basis
	hand_r.basis = weapon_basis
