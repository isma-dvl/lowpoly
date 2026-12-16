extends CharacterBody3D

signal health_changed(value: int)
signal ammo_changed(current: int, reserve: int)
signal player_killed(killer_id: int, victim_id: int)
signal hit_confirmed(zone: int)
signal damaged(attacker_id: int)
signal weapon_changed(weapon_id: int)
signal zoom_changed(active: bool)

const WALK_SPEED := 7.0
const SPRINT_SPEED := 10.5
const JUMP_VELOCITY := 5.2
const MOUSE_SENSITIVITY := 0.0022
const MAX_HEALTH := 100
const WeaponDB = preload("res://scripts/weapons.gd")
const EYE_HEIGHT := 1.58
const SLIDE_DURATION := 0.85
const SLIDE_COOLDOWN := 0.9
const SLIDE_EYE := 0.8
const SLIDE_BOOST := 1.4
const SLIDE_HEIGHT_SCALE := 0.55
const LAYER_WORLD := 1
const LAYER_PLAYER := 2
const LAYER_HITBOX := 4
const CharacterRig = preload("res://scripts/character_rig.gd")
const AssetsLib = preload("res://scripts/assets.gd")
const FpArms = preload("res://scripts/fp_arms.gd")
const TEAM_COLORS := [Color(0.25, 0.55, 1.0), Color(1.0, 0.55, 0.15)]

static var _flash_tex: Texture2D
static var _hole_tex: Texture2D
static var _flash_mat: StandardMaterial3D
static var _tracer_mat: StandardMaterial3D
static var _tracer_mesh: BoxMesh
static var _hole_mat: StandardMaterial3D
static var _hole_mesh: QuadMesh
static var _chip_meshes: Dictionary = {}
static var _shell_meshes: Dictionary = {}
static var _part_mats: Dictionary = {}
static var _holes: Array = []
const MAX_HOLES := 60

var input_enabled := false
var health := MAX_HEALTH
var ammo := 30
var reserve_ammo := 120
var weapon_id := 0
var weapon_slots: Array = [0, 4]
var current_slot := 0
var ammo_state: Dictionary = {}
var primary := 0
var accent_index := 0
var hat_name := ""
var hat_node: Node3D
var rig: RefCounted
var hitboxes: Array = []
var rig_last_pos := Vector3.ZERO
var rig_speed := 0.0
var rig_pitch := 0.0
var weapon_base := Vector3(0.26, -0.26, -0.45)
var mag_base := Vector3(0.0, -0.07, -0.06)
var reload_total := 1.45
var switch_anim := 0.0
var zoomed := false
var shot_seq := 0
var mouse_sensitivity := MOUSE_SENSITIVITY
var base_fov := 85.0
var ui_blocking := false
var sliding := false
var slide_time := 0.0
var slide_cooldown := 0.0
var slide_dir := Vector3.ZERO
var slide_speed := 0.0
var slide_blend := 0.0
var eye_current := EYE_HEIGHT
var height_scale := 1.0
var collision_shape: CollisionShape3D
var body_capsule: CapsuleShape3D
var body_capsule_mesh: CapsuleMesh
var last_sent_slide := false
var pending_tracers: Array = []
var step_distance := 0.0
var last_step_pos := Vector3.ZERO
var last_sent_pos := Vector3(1.0e9, 0.0, 0.0)
var last_sent_yaw := 0.0
var last_sent_pitch := 0.0
var last_sent_time := 0.0
var fire_cooldown := 0.0
var shot_pending := false
var reload_timer := 0.0
var is_reloading := false
var pitch := 0.0
var remote_target_position := Vector3.ZERO
var remote_target_yaw := 0.0
var remote_target_pitch := 0.0
var team := 0
var display_name := ""
var frozen := false
var fire_allowed := true
var sync_tick := 0
var born_time := 0.0
var last_accepted_pos := Vector3.ZERO
var last_accepted_time := 0.0
var last_force_time := 0.0
var body_mesh: MeshInstance3D
var camera: Camera3D
var weapon_root: Node3D
var weapon_flash: Node3D
var muzzle: Node3D
var eject_point: Node3D
var hand_left_marker: Node3D
var hand_right_marker: Node3D
var fp_arms: RefCounted
var tp_reload_timer := 0.0
var tp_reload_total := 1.0
var muzzle_light: OmniLight3D
var mag_node: Node3D
var flash_timer := 0.0
var bob_time := 0.0
var bob_amount := 0.0
var sprint_blend := 0.0
var recoil := 0.0
var camera_kick := 0.0
var land_kick := 0.0
var was_on_floor := true
var sway := Vector2.ZERO
var sway_target := Vector2.ZERO
var label_3d: Label3D

func _ready() -> void:
	collision_layer = LAYER_PLAYER
	collision_mask = LAYER_WORLD | LAYER_PLAYER
	_build_player()
	remote_target_position = global_position
	last_accepted_pos = global_position
	last_accepted_time = Time.get_ticks_msec() / 1000.0
	born_time = last_accepted_time
	health_changed.emit(health)
	ammo_changed.emit(ammo, reserve_ammo)
	if is_multiplayer_authority():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_player() -> void:
	# Collision de déplacement (les tirs, eux, touchent les boîtes de zone du corps).
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.8
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	collision_shape = collision
	body_capsule = capsule

	# Personnage 3D (invisible pour son propre joueur : vue à la première personne).
	rig = CharacterRig.create(team_color(), _accent_color())
	if rig != null:
		add_child(rig.root)
		rig.set_meshes_visible(not is_multiplayer_authority())
		rig.update(0.0, 0.0, WALK_SPEED, SPRINT_SPEED, false, false, 0.0)
	else:
		# Modèle introuvable : capsule de secours.
		var capsule_mesh := CapsuleMesh.new()
		capsule_mesh.radius = 0.36
		capsule_mesh.height = 1.8
		body_mesh = MeshInstance3D.new()
		body_mesh.mesh = capsule_mesh
		body_capsule_mesh = capsule_mesh
		body_mesh.position.y = 0.9
		var body_material := StandardMaterial3D.new()
		body_material.albedo_color = team_color()
		body_material.roughness = 0.85
		body_mesh.material_override = body_material
		body_mesh.visible = not is_multiplayer_authority()
		add_child(body_mesh)
	_build_hitboxes()

	label_3d = Label3D.new()
	label_3d.position.y = 2.35
	label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label_3d.text = display_name if display_name != "" else "P%d" % get_multiplayer_authority()
	label_3d.modulate = team_color().lightened(0.35)
	label_3d.visible = not is_multiplayer_authority()
	label_3d.font_size = 48
	add_child(label_3d)

	camera = Camera3D.new()
	camera.name = "PlayerCamera"
	camera.position = Vector3(0, 1.58, 0)
	camera.current = false
	camera.fov = base_fov
	camera.near = 0.02
	add_child(camera)

	if is_multiplayer_authority():
		fp_arms = FpArms.create(camera, team_color())

	# Arme : à la première personne sous la caméra ; vue des autres, dans les mains du personnage.
	weapon_root = Node3D.new()
	if rig != null and not is_multiplayer_authority():
		rig.aim_rig.add_child(weapon_root)
	else:
		camera.add_child(weapon_root)
	_build_hat()
	apply_loadout(primary)

	# La caméra doit être activée après son entrée dans l'arbre de scène.
	if is_multiplayer_authority():
		call_deferred("_activate_local_camera")

# ---------------------------------------------------------------- boîtes de zone (tête / torse / jambes)

func _make_hitbox(zone: int, parent: Node3D, shape: Shape3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "Hitbox_%s" % WeaponDB.ZONE_NAMES[zone]
	body.collision_layer = LAYER_HITBOX
	body.collision_mask = 0
	body.position = pos
	body.set_meta("player", self)
	body.set_meta("zone", zone)
	var shape_node := CollisionShape3D.new()
	shape_node.shape = shape
	body.add_child(shape_node)
	parent.add_child(body)
	hitboxes.append(body)

func _build_hitboxes() -> void:
	var head_shape := SphereShape3D.new()
	head_shape.radius = 0.28
	var torso_shape := BoxShape3D.new()
	torso_shape.size = Vector3(0.62, 0.60, 0.40)
	var leg_shape := BoxShape3D.new()
	leg_shape.size = Vector3(0.26, 0.72, 0.28)
	if rig != null:
		# Attachées aux os : elles suivent la marche, la glissade, la chute...
		_make_hitbox(WeaponDB.ZONE_HEAD, rig.head, head_shape, Vector3(0, 0.25, 0))
		_make_hitbox(WeaponDB.ZONE_TORSO, rig.torso, torso_shape, Vector3(0, 0.28, 0))
		_make_hitbox(WeaponDB.ZONE_LEGS, rig.thigh_l, leg_shape, Vector3(0, -0.33, 0))
		_make_hitbox(WeaponDB.ZONE_LEGS, rig.thigh_r, leg_shape, Vector3(0, -0.33, 0))
	else:
		_make_hitbox(WeaponDB.ZONE_HEAD, self, head_shape, Vector3(0, 1.51, 0))
		_make_hitbox(WeaponDB.ZONE_TORSO, self, torso_shape, Vector3(0, 1.04, 0))
		_make_hitbox(WeaponDB.ZONE_LEGS, self, leg_shape, Vector3(-0.13, 0.37, 0))
		_make_hitbox(WeaponDB.ZONE_LEGS, self, leg_shape, Vector3(0.13, 0.37, 0))

func hitbox_rids() -> Array[RID]:
	var result: Array[RID] = [get_rid()]
	for box in hitboxes:
		result.append(box.get_rid())
	return result

func set_hitboxes_enabled(enabled: bool) -> void:
	for box in hitboxes:
		box.collision_layer = LAYER_HITBOX if enabled else 0

# Zone de la boîte la plus proche d'un point (sert au serveur quand son propre tir de contrôle rate à cause du retard réseau).
func zone_near(point: Vector3) -> int:
	var best_zone := WeaponDB.ZONE_TORSO
	var best := 1.2
	var radii := [0.28, 0.35, 0.35]
	for box in hitboxes:
		var zone: int = box.get_meta("zone")
		var d := point.distance_to(box.global_position) - float(radii[zone])
		if d < best:
			best = d
			best_zone = zone
	return best_zone

func _activate_local_camera() -> void:
	if not is_instance_valid(camera) or not is_multiplayer_authority():
		return
	camera.make_current()

func team_color() -> Color:
	return TEAM_COLORS[clampi(team, 0, TEAM_COLORS.size() - 1)]

func set_display_name(value: String) -> void:
	display_name = value
	if is_instance_valid(label_3d):
		label_3d.text = value

func _accent_color() -> Color:
	return WeaponDB.ACCENTS[clampi(accent_index, 0, WeaponDB.ACCENTS.size() - 1)]

func _model_color(key: String) -> Color:
	match key:
		"metal":
			return Color(0.17, 0.19, 0.22)
		"dark":
			return Color(0.09, 0.10, 0.12)
		"black":
			return Color(0.04, 0.045, 0.05)
		"polymer":
			return Color(0.22, 0.21, 0.19)
		"wood":
			return Color(0.36, 0.24, 0.14)
		"accent":
			return _accent_color()
	return Color.WHITE

func _build_weapon_model() -> void:
	for child in weapon_root.get_children():
		weapon_root.remove_child(child)
		child.queue_free()
	muzzle = null
	mag_node = null
	eject_point = null
	hand_left_marker = null
	hand_right_marker = null
	var first_person := rig == null or is_multiplayer_authority()
	var legacy: Dictionary = WeaponDB.MODELS[weapon_id]
	weapon_base = legacy["base"]
	weapon_root.position = weapon_base
	weapon_root.rotation = Vector3.ZERO

	# Modèle .glb de l'arme (assets/weapons) ; si le fichier manque, version de secours faite de boîtes.
	var model := AssetsLib.load_model("weapons/%s.glb" % String(WeaponDB.MODEL_FILES[weapon_id]))
	if model != null:
		AssetsLib.recolor(model, "accent", _accent_color())
		AssetsLib.disable_shadows(model)
		weapon_root.add_child(model)
		muzzle = AssetsLib.find_marker(model, "Muzzle")
		mag_node = AssetsLib.find_marker(model, "Magazine")
		eject_point = AssetsLib.find_marker(model, "EjectPoint")
		hand_left_marker = AssetsLib.find_marker(model, "LeftHand")
		hand_right_marker = AssetsLib.find_marker(model, "RightHand")
	else:
		_build_fallback_weapon(legacy)
	mag_base = mag_node.position if mag_node != null else Vector3.ZERO
	_attach_muzzle_effects()
	if not first_person:
		rig.attach_weapon(weapon_root, weapon_root.to_local(hand_left_marker.global_position), weapon_root.to_local(hand_right_marker.global_position))

# Version de secours (fichier .glb absent) : l'arme est assemblée à partir de boîtes.
func _build_fallback_weapon(legacy: Dictionary) -> void:
	for part in legacy["parts"]:
		_weapon_part(part[0], part[1], _model_color(part[2]))
	mag_node = Node3D.new()
	mag_node.name = "Magazine"
	mag_node.position = legacy["mag_base"]
	weapon_root.add_child(mag_node)
	for part in legacy["mag"]:
		_weapon_part(part[0], part[1], _model_color(part[2]), mag_node)
	muzzle = _marker("Muzzle", legacy["muzzle"])
	hand_left_marker = _marker("LeftHand", legacy["left_hand"])
	hand_right_marker = _marker("RightHand", legacy["right_hand"])
	eject_point = _marker("EjectPoint", Vector3(0.045, 0.04, 0.02))

func _marker(marker_name: String, pos: Vector3) -> Node3D:
	var marker := Node3D.new()
	marker.name = marker_name
	marker.position = pos
	weapon_root.add_child(marker)
	return marker

# Lumière et flash de bouche, accrochés au point "Muzzle" de l'arme.
func _attach_muzzle_effects() -> void:
	if muzzle == null:
		muzzle = _marker("Muzzle", Vector3(0, 0.03, -0.6))
	muzzle_light = OmniLight3D.new()
	muzzle_light.light_color = Color(1.0, 0.7, 0.3)
	muzzle_light.light_energy = 3.0
	muzzle_light.omni_range = 5.0
	muzzle_light.shadow_enabled = false
	muzzle_light.visible = false
	muzzle.add_child(muzzle_light)

	weapon_flash = Node3D.new()
	weapon_flash.visible = false
	muzzle.add_child(weapon_flash)
	if _flash_mat == null:
		_flash_mat = StandardMaterial3D.new()
		_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_flash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_flash_mat.albedo_texture = _flash_texture()
	for i in range(2):
		var quad := QuadMesh.new()
		quad.size = Vector2(0.30, 0.30) if i == 0 else Vector2(0.45, 0.14)
		var flash_instance := MeshInstance3D.new()
		flash_instance.mesh = quad
		flash_instance.material_override = _flash_mat
		flash_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i == 1:
			flash_instance.rotation_degrees.y = 90.0
		weapon_flash.add_child(flash_instance)

# Douille éjectée (laiton ; rouge pour le fusil à pompe).
func _eject_shell() -> void:
	var parent := get_parent()
	if eject_point == null or parent == null or not is_instance_valid(eject_point):
		return
	var shotgun := weapon_id == WeaponDB.SHOTGUN
	var kind := 1 if shotgun else 0
	if not _shell_meshes.has(kind):
		var shell := BoxMesh.new()
		shell.size = Vector3(0.02, 0.02, 0.055) if shotgun else Vector3(0.012, 0.012, 0.035)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.80, 0.15, 0.10) if shotgun else Color(0.92, 0.72, 0.25)
		material.metallic = 0.6
		material.roughness = 0.4
		shell.material = material
		_shell_meshes[kind] = shell
	var casing := CPUParticles3D.new()
	casing.one_shot = true
	casing.emitting = false
	casing.amount = 1
	casing.lifetime = 1.2
	casing.explosiveness = 1.0
	casing.mesh = _shell_meshes[kind]
	var side := eject_point.global_transform.basis.x.normalized()
	casing.direction = (side + Vector3.UP * 0.7).normalized()
	casing.spread = 14.0
	casing.initial_velocity_min = 1.8
	casing.initial_velocity_max = 2.8
	casing.gravity = Vector3(0, -9.8, 0)
	casing.angular_velocity_min = -540.0
	casing.angular_velocity_max = 540.0
	parent.add_child(casing)
	casing.global_position = eject_point.global_position
	casing.restart()
	casing.emitting = true
	get_tree().create_timer(1.6).timeout.connect(func():
		if is_instance_valid(casing):
			casing.queue_free()
	)

func _weapon_part(pos: Vector3, size: Vector3, color: Color, parent: Node3D = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not _part_mats.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.metallic = 0.3
		material.roughness = 0.6
		_part_mats[color] = material
	instance.material_override = _part_mats[color]
	(parent if parent != null else weapon_root).add_child(instance)
	return instance

func _weapon_limb(from: Vector3, to: Vector3, thickness: float, color: Color) -> void:
	var length := from.distance_to(to)
	var limb := _weapon_part(Vector3.ZERO, Vector3(thickness, thickness, length), color)
	limb.transform = Transform3D(Basis.looking_at((to - from).normalized(), Vector3.UP), (from + to) * 0.5)

# ---------- Armes : équipement, changement, personnalisation ----------

# Écartement du viseur en pixels : arme, déplacement, saut et recul.
func crosshair_spread() -> float:
	var moving := clampf(Vector2(velocity.x, velocity.z).length() / SPRINT_SPEED, 0.0, 1.0)
	var air := 0.0 if is_on_floor() else 1.0
	return float(wd()["spread"]) * 260.0 + moving * 9.0 + recoil * 5.0 + air * 7.0

func current_eye_height() -> float:
	return SLIDE_EYE if sliding else EYE_HEIGHT

# Forme du joueur : plus bas pendant la glissade (hitbox, corps visible, nom, couvre-chef).
func _apply_slide_shape(active: bool) -> void:
	var scale_target := SLIDE_HEIGHT_SCALE if active else 1.0
	if is_equal_approx(scale_target, height_scale) and sliding == active:
		return
	var was_sliding := sliding
	sliding = active
	height_scale = scale_target
	# Seule la capsule de déplacement change ; le corps et les boîtes de zone suivent l'animation de glissade.
	if is_instance_valid(body_capsule):
		body_capsule.height = 1.8 * height_scale
		collision_shape.position.y = 0.9 * height_scale
	if is_instance_valid(body_capsule_mesh):
		body_capsule_mesh.height = 1.8 * height_scale
		body_mesh.position.y = 0.9 * height_scale
	if is_instance_valid(label_3d):
		label_3d.position.y = 1.6 if active else 2.35
	if active and not was_sliding and not is_multiplayer_authority():
		_play_3d("slide", global_position, -4.0)

func _try_slide() -> void:
	if not is_multiplayer_authority() or not input_enabled or ui_blocking or frozen or health <= 0:
		return
	if sliding or slide_cooldown > 0.0 or not is_on_floor():
		return
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	if horizontal.length() < WALK_SPEED * 0.95:
		return
	_set_zoom(false)
	slide_dir = horizontal.normalized()
	slide_speed = minf(maxf(horizontal.length(), SPRINT_SPEED) * SLIDE_BOOST, SPRINT_SPEED * 1.45)
	slide_time = SLIDE_DURATION
	_apply_slide_shape(true)
	_play_2d("slide", -4.0)

func _end_slide() -> void:
	if sliding:
		slide_cooldown = SLIDE_COOLDOWN
	slide_time = 0.0
	_apply_slide_shape(false)

func wd() -> Dictionary:
	return WeaponDB.DATA[weapon_id]

func _sfx() -> Node:
	var main := get_parent()
	if main != null and "sfx" in main:
		return main.sfx
	return null

func _play_2d(sound: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var sfx := _sfx()
	if sfx != null:
		sfx.play(sound, volume_db, pitch)

func _play_3d(sound: String, pos: Vector3, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var sfx := _sfx()
	if sfx != null:
		sfx.play_at(sound, pos, volume_db, pitch)

func _valid_weapon(id: int) -> bool:
	return id >= 0 and id < WeaponDB.DATA.size()

func apply_loadout(primary_id: int) -> void:
	primary = primary_id
	weapon_slots = [primary_id, WeaponDB.PISTOL]
	current_slot = 0
	if is_multiplayer_authority():
		ammo_state.clear()
		for id in weapon_slots:
			ammo_state[id] = [int(WeaponDB.DATA[id]["mag"]), int(WeaponDB.DATA[id]["reserve"])]
	_equip(primary_id, false)

func _equip(id: int, store: bool = true) -> void:
	if store and is_multiplayer_authority():
		ammo_state[weapon_id] = [ammo, reserve_ammo]
	weapon_id = id
	reload_total = float(wd()["reload"])
	if is_multiplayer_authority():
		var saved: Array = ammo_state.get(id, [int(wd()["mag"]), int(wd()["reserve"])])
		ammo = int(saved[0])
		reserve_ammo = int(saved[1])
	is_reloading = false
	tp_reload_timer = 0.0
	if rig != null:
		rig.reload_hump = 0.0
	_set_zoom(false)
	fire_cooldown = 0.25 if store else 0.0
	if is_instance_valid(weapon_root):
		_build_weapon_model()
	ammo_changed.emit(ammo, reserve_ammo)
	weapon_changed.emit(weapon_id)

func switch_slot(slot: int) -> void:
	if slot == current_slot or slot < 0 or slot >= weapon_slots.size() or health <= 0:
		return
	current_slot = slot
	if int(weapon_slots[slot]) == weapon_id:
		return
	_equip(int(weapon_slots[slot]))
	_play_2d("switch", -6.0)
	switch_anim = 1.0
	_broadcast_weapon()

func _set_zoom(active: bool) -> void:
	if zoomed != active:
		zoomed = active
		zoom_changed.emit(active)

func _broadcast_reload(duration: float) -> void:
	if not multiplayer.has_multiplayer_peer():
		return
	if multiplayer.is_server():
		_server_send("remote_reload", [duration])
	else:
		rpc_id(1, "relay_reload", duration)

@rpc("any_peer", "call_remote", "reliable")
func relay_reload(duration: float) -> void:
	if not multiplayer.is_server() or multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	_start_remote_reload(clampf(duration, 0.2, 5.0))
	_server_send("remote_reload", [clampf(duration, 0.2, 5.0)])

@rpc("any_peer", "call_remote", "reliable")
func remote_reload(duration: float) -> void:
	if multiplayer.get_remote_sender_id() != 1 or is_multiplayer_authority():
		return
	_start_remote_reload(clampf(duration, 0.2, 5.0))

func _start_remote_reload(duration: float) -> void:
	tp_reload_total = duration
	tp_reload_timer = duration
	_play_3d("reload", global_position, -6.0)

# Animation du rechargement chez les autres joueurs : chargeur qui sort, main gauche qui le suit, arme qui s'incline.
func _update_remote_reload(delta: float) -> void:
	if tp_reload_timer <= 0.0:
		return
	tp_reload_timer = maxf(0.0, tp_reload_timer - delta)
	var progress := 1.0 - clampf(tp_reload_timer / tp_reload_total, 0.0, 1.0)
	if tp_reload_timer <= 0.0:
		if mag_node != null:
			mag_node.position = mag_base
		if rig != null:
			rig.reload_hump = 0.0
		return
	if mag_node != null:
		mag_node.position = mag_base + Vector3(0.0, _mag_offset(progress), 0.0)
	if rig != null and mag_node != null:
		rig.reload_hump = clampf(sin(progress * PI) * 1.6, 0.0, 1.0)
		rig.reload_hand_target = rig.aim_rig.to_local(mag_node.global_position + weapon_root.global_transform.basis.y * -0.07)

func _broadcast_weapon() -> void:
	if not multiplayer.has_multiplayer_peer():
		return
	if multiplayer.is_server():
		_server_send("remote_set_weapon", [weapon_id])
	else:
		rpc_id(1, "relay_weapon", weapon_id)

# Envoie un RPC à tous les clients prêts (sauf le propriétaire du joueur).
func _server_send(method: String, args: Array) -> void:
	var main := get_parent()
	var owner_id := get_multiplayer_authority()
	for id in multiplayer.get_peers():
		if id != owner_id and main.has_method("is_peer_ready") and main.is_peer_ready(id):
			callv("rpc_id", [id, method] + args)

@rpc("any_peer", "call_remote", "reliable")
func relay_weapon(id: int) -> void:
	if not multiplayer.is_server() or multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	if not _valid_weapon(id):
		return
	_equip(id, false)
	_server_send("remote_set_weapon", [id])

@rpc("any_peer", "call_remote", "reliable")
func remote_set_weapon(id: int) -> void:
	if multiplayer.get_remote_sender_id() != 1 or is_multiplayer_authority():
		return
	if _valid_weapon(id):
		_equip(id, false)

@rpc("any_peer", "call_local", "reliable")
func receive_loadout(primary_id: int) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != 0 and sender != 1:
		return
	if _valid_weapon(primary_id):
		apply_loadout(primary_id)

func apply_customization(accent: int, hat: String) -> void:
	accent = clampi(accent, 0, WeaponDB.ACCENTS.size() - 1)
	if accent == accent_index and hat == hat_name:
		return
	var accent_changed := accent != accent_index
	accent_index = accent
	hat_name = hat
	if rig != null and accent_changed:
		rig.recolor(team_color(), _accent_color())
	_build_hat()
	if accent_changed and is_instance_valid(weapon_root):
		_build_weapon_model()

func _build_hat() -> void:
	if is_instance_valid(hat_node):
		hat_node.get_parent().remove_child(hat_node)
		hat_node.queue_free()
	hat_node = null
	if hat_name == "":
		return
	var model := AssetsLib.load_model("hats/" + hat_name + ".glb")
	if model == null:
		return   # chapeau inconnu (fichier absent chez ce joueur) : on n'en affiche pas
	AssetsLib.recolor(model, "accent", _accent_color())
	if rig != null:
		rig.hat_attach.add_child(model)
	else:
		add_child(model)
		model.position.y = 1.78
	model.visible = not is_multiplayer_authority()
	hat_node = model

static func _flash_texture() -> Texture2D:
	if _flash_tex == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		gradient.colors = PackedColorArray([Color(1.0, 0.95, 0.7, 1.0), Color(1.0, 0.6, 0.2, 0.7), Color(1.0, 0.3, 0.0, 0.0)])
		var tex := GradientTexture2D.new()
		tex.gradient = gradient
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		tex.width = 128
		tex.height = 128
		_flash_tex = tex
	return _flash_tex

static func _bullet_hole_texture() -> Texture2D:
	if _hole_tex == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		gradient.colors = PackedColorArray([Color(0, 0, 0, 0.95), Color(0.02, 0.02, 0.02, 0.6), Color(0, 0, 0, 0.0)])
		var tex := GradientTexture2D.new()
		tex.gradient = gradient
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		tex.width = 64
		tex.height = 64
		_hole_tex = tex
	return _hole_tex

func set_input_enabled(value: bool) -> void:
	input_enabled = value
	if is_instance_valid(camera) and value:
		camera.make_current()
	if value:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if not is_multiplayer_authority() or not input_enabled or ui_blocking:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			# Si la souris a été libérée avec Échap, un clic dans le jeu la reprend.
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				if is_instance_valid(camera):
					camera.make_current()
				return
			_try_shoot()
			return
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				if float(wd()["zoom"]) > 0.0 and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not is_reloading:
					_set_zoom(true)
			else:
				_set_zoom(false)
			return
		if event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			switch_slot(1 - current_slot)
			return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := mouse_sensitivity * (camera.fov / base_fov if zoomed else 1.0)
		rotate_y(-event.relative.x * sens)
		pitch = clamp(pitch - event.relative.y * sens, deg_to_rad(-88), deg_to_rad(88))
		camera.rotation.x = pitch
		sway_target.x = clampf(sway_target.x - event.relative.x * 0.0008, -0.06, 0.06)
		sway_target.y = clampf(sway_target.y - event.relative.y * 0.0008, -0.06, 0.06)

	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R:
				_start_reload()
			KEY_1:
				switch_slot(0)
			KEY_2:
				switch_slot(1)
			KEY_C, KEY_CTRL:
				_try_slide()

func _process(delta: float) -> void:
	if flash_timer > 0.0:
		flash_timer -= delta
		if flash_timer <= 0.0:
			if is_instance_valid(weapon_flash):
				weapon_flash.visible = false
			if is_instance_valid(muzzle_light):
				muzzle_light.visible = false
	if is_multiplayer_authority() and is_instance_valid(weapon_root):
		_update_viewmodel(delta)
		_flush_pending_tracers()
	_update_footsteps()
	if not is_multiplayer_authority():
		_update_remote_reload(delta)
	_update_rig(delta)

# Les traînées sont créées APRÈS la mise à jour de la pose de l'arme (recul compris),
# pour partir exactement du même point que le flash de bouche.
func _flush_pending_tracers() -> void:
	if pending_tracers.is_empty():
		return
	for end_point in pending_tracers:
		_spawn_tracer(_tracer_origin(end_point), end_point)
	pending_tracers.clear()

func _tracer_origin(end_point: Vector3) -> Vector3:
	if is_instance_valid(muzzle) and weapon_root.visible:
		return muzzle.global_position
	# Lunette : l'arme est cachée, la traînée part juste devant le viseur.
	var cam_pos := camera.global_position
	return cam_pos + (end_point - cam_pos).normalized() * 0.6 - camera.global_transform.basis.y * 0.04

# Anime le personnage 3D (vitesse, glissade, saut, visée) ; les autres joueurs en voient le résultat.
func _update_rig(delta: float) -> void:
	if rig == null or delta <= 0.0:
		return
	var flat_speed := 0.0
	var airborne := false
	if is_multiplayer_authority():
		flat_speed = Vector2(velocity.x, velocity.z).length()
		airborne = not is_on_floor()
		rig_pitch = pitch
	else:
		var moved := global_position - rig_last_pos
		var instant := Vector2(moved.x, moved.z).length() / delta
		rig_speed = lerpf(rig_speed, minf(instant, 14.0), minf(1.0, delta * 10.0))
		flat_speed = rig_speed
		airborne = absf(moved.y) / delta > 1.2
		rig_pitch = lerpf(rig_pitch, remote_target_pitch, minf(1.0, delta * 14.0))
	rig_last_pos = global_position
	rig.update(delta, flat_speed, WALK_SPEED, SPRINT_SPEED, sliding, airborne, rig_pitch)

func _update_footsteps() -> void:
	var flat := Vector2(global_position.x - last_step_pos.x, global_position.z - last_step_pos.z).length()
	var vertical := absf(global_position.y - last_step_pos.y)
	last_step_pos = global_position
	if health <= 0 or not visible or flat > 2.0:
		step_distance = 0.0
		return
	var grounded := is_on_floor() if is_multiplayer_authority() else vertical < 0.02
	if not grounded or flat < 0.0005:
		return
	step_distance += flat
	if step_distance >= 2.4:
		step_distance = 0.0
		if is_multiplayer_authority():
			_play_2d("step", -16.0, randf_range(0.9, 1.1))
		else:
			_play_3d("step", global_position, -8.0, randf_range(0.9, 1.1))

func _update_viewmodel(delta: float) -> void:
	var blend := minf(1.0, delta * 8.0)
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var alive := input_enabled and health > 0
	var moving := alive and is_on_floor() and horizontal_speed > 0.5
	var sprinting := moving and Input.is_key_pressed(KEY_SHIFT) and not is_reloading

	bob_amount = lerpf(bob_amount, clampf(horizontal_speed / WALK_SPEED, 0.0, 1.5) if moving else 0.0, blend)
	bob_time += delta * horizontal_speed * 1.25
	sprint_blend = lerpf(sprint_blend, 1.0 if sprinting else 0.0, minf(1.0, delta * 9.0))
	slide_blend = lerpf(slide_blend, 1.0 if sliding else 0.0, minf(1.0, delta * 10.0))
	eye_current = lerpf(eye_current, SLIDE_EYE if sliding else EYE_HEIGHT, minf(1.0, delta * 12.0))
	camera.position.y = eye_current
	recoil = lerpf(recoil, 0.0, minf(1.0, delta * 14.0))
	camera_kick = lerpf(camera_kick, 0.0, minf(1.0, delta * 10.0))
	land_kick = lerpf(land_kick, 0.0, minf(1.0, delta * 9.0))
	sway = sway.lerp(sway_target, minf(1.0, delta * 12.0))
	sway_target = sway_target.lerp(Vector2.ZERO, minf(1.0, delta * 8.0))

	var reload_progress := 0.0
	if is_reloading:
		reload_progress = 1.0 - clampf(reload_timer / reload_total, 0.0, 1.0)
	var tilt := sin(reload_progress * PI) if is_reloading else 0.0

	var pos := weapon_base
	pos.x += sin(bob_time) * 0.010 * bob_amount + sway.x * 0.5 - tilt * 0.10
	pos.y += sin(bob_time * 2.0) * 0.008 * bob_amount + tilt * 0.08 - land_kick - sprint_blend * 0.04 - switch_anim * 0.25 - slide_blend * 0.05
	pos.y -= clampf(velocity.y * 0.006, -0.04, 0.04)
	pos.z += recoil * 0.06
	weapon_root.position = pos
	weapon_root.rotation = Vector3(
		recoil * 0.07 - tilt * 0.15 - sprint_blend * 0.20 - switch_anim * 0.5 - slide_blend * 0.10 + sway.y,
		sprint_blend * 0.50 + sway.x,
		tilt * 0.50 - sprint_blend * 0.20 + slide_blend * 0.18 + sin(bob_time) * 0.01 * bob_amount
	)
	if is_instance_valid(mag_node):
		mag_node.position = mag_base + Vector3(0.0, _mag_offset(reload_progress), 0.0)

	camera.rotation.x = pitch + camera_kick * 0.012
	var target_fov := base_fov + 6.0 * sprint_blend
	if zoomed:
		target_fov = base_fov / maxf(1.0, float(wd()["zoom"]))
	camera.fov = lerpf(camera.fov, target_fov, minf(1.0, delta * 14.0))
	weapon_root.visible = not (zoomed and camera.fov < 60.0)
	if fp_arms != null:
		var hump := clampf(sin(reload_progress * PI) * 1.6, 0.0, 1.0) if is_reloading else 0.0
		fp_arms.update(weapon_root, hand_left_marker, hand_right_marker, mag_node, hump, weapon_root.visible)

func _mag_offset(p: float) -> float:
	if p < 0.25:
		return 0.0
	if p < 0.45:
		return -0.22 * (p - 0.25) / 0.20
	if p < 0.65:
		return -0.22
	if p < 0.85:
		return -0.22 * (1.0 - (p - 0.65) / 0.20)
	return 0.0

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		if global_position.distance_to(remote_target_position) > 5.0:
			global_position = remote_target_position
		global_position = global_position.lerp(remote_target_position, min(1.0, delta * 14.0))
		rotation.y = lerp_angle(rotation.y, remote_target_yaw, min(1.0, delta * 14.0))
		if is_instance_valid(camera):
			camera.rotation.x = lerp_angle(camera.rotation.x, remote_target_pitch, min(1.0, delta * 14.0))
		return

	if fire_cooldown > 0.0:
		fire_cooldown -= delta
	switch_anim = maxf(0.0, switch_anim - delta * 4.0)
	if is_reloading:
		reload_timer -= delta
		if reload_timer <= 0.0:
			_finish_reload()

	# Tir automatique : on maintient le clic gauche.
	if bool(wd()["auto"]) and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not ui_blocking:
		_try_shoot()

	# Les requêtes physiques sont exécutées pendant le tick physique,
	# pas directement depuis l'événement de souris.
	if shot_pending:
		shot_pending = false
		_perform_shot_raycast()

	if not input_enabled or health <= 0:
		_set_zoom(false)
		if sliding:
			_end_slide()
		velocity = Vector3.ZERO
		return

	var input_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z):
		input_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		input_dir.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_Q):
		input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		input_dir.x += 1.0
	if frozen or ui_blocking:
		input_dir = Vector2.ZERO
	input_dir = input_dir.normalized()
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var speed := SPRINT_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
	speed *= float(wd()["speed"])
	if zoomed:
		speed *= 0.55
	slide_cooldown = maxf(0.0, slide_cooldown - delta)
	if sliding:
		slide_time -= delta
		var slide_ratio := clampf(slide_time / SLIDE_DURATION, 0.0, 1.0)
		var slide_now := lerpf(WALK_SPEED * 0.6, slide_speed, slide_ratio * slide_ratio)
		velocity.x = slide_dir.x * slide_now
		velocity.z = slide_dir.z * slide_now
		if slide_time <= 0.0 or not is_on_floor():
			_end_slide()
	elif direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED * 7.0 * delta)

	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		if Input.is_key_pressed(KEY_SPACE) and not frozen and not ui_blocking:
			velocity.y = JUMP_VELOCITY
			if sliding:
				_end_slide()

	var pre_vy := velocity.y
	move_and_slide()
	var now_on_floor := is_on_floor()
	if now_on_floor and not was_on_floor:
		land_kick = clampf(-pre_vy * 0.012, 0.0, 0.12)
		if land_kick > 0.03:
			_play_2d("land", -8.0)
	was_on_floor = now_on_floor
	# Position envoyée à 30 Hz (un tick physique sur deux).
	sync_tick += 1
	if sync_tick % 2 == 0:
		_sync_transform()

func _sync_transform() -> void:
	if not multiplayer.has_multiplayer_peer():
		return
	# Inutile d'envoyer la même position en boucle : un battement de cœur toutes les 0,5 s suffit.
	var now := Time.get_ticks_msec() / 1000.0
	if global_position.is_equal_approx(last_sent_pos) and is_equal_approx(rotation.y, last_sent_yaw) \
			and is_equal_approx(pitch, last_sent_pitch) and sliding == last_sent_slide and now - last_sent_time < 0.5:
		return
	last_sent_slide = sliding
	last_sent_pos = global_position
	last_sent_yaw = rotation.y
	last_sent_pitch = pitch
	last_sent_time = now
	if multiplayer.is_server():
		_relay_transform(global_position, rotation.y, pitch, sliding)
	else:
		rpc_id(1, "sync_transform", global_position, rotation.y, pitch, sliding)

func _relay_transform(pos: Vector3, yaw: float, camera_pitch: float, slide: bool) -> void:
	# On n'envoie qu'aux clients qui ont déjà créé leurs joueurs, et pas dans la
	# toute première fraction de seconde de ce joueur (le temps que son apparition
	# arrive chez tout le monde).
	if Time.get_ticks_msec() / 1000.0 - born_time < 0.6:
		return
	var main := get_parent()
	var owner_id := get_multiplayer_authority()
	for id in multiplayer.get_peers():
		if id != owner_id and main.has_method("is_peer_ready") and main.is_peer_ready(id):
			rpc_id(id, "relay_transform", pos, yaw, camera_pitch, slide, owner_id)

@rpc("any_peer", "call_remote", "unreliable_ordered")
func sync_transform(pos: Vector3, yaw: float, camera_pitch: float, slide: bool) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	if health <= 0:
		return
	# Validation serveur : un client ne peut pas se téléporter ni dépasser
	# largement la vitesse maximale. Sinon on le replace à sa dernière position valide.
	var now := Time.get_ticks_msec() / 1000.0
	var elapsed := clampf(now - last_accepted_time, 0.016, 0.5)
	var moved := pos - last_accepted_pos
	var horizontal := Vector2(moved.x, moved.z).length()
	if horizontal > elapsed * SPRINT_SPEED * 1.6 + 1.0 or absf(moved.y) > elapsed * 30.0 + 1.5:
		if now - last_force_time > 0.25:
			last_force_time = now
			rpc_id(get_multiplayer_authority(), "force_position", last_accepted_pos)
		return
	last_accepted_pos = pos
	last_accepted_time = now
	# Le serveur met aussi à jour sa copie locale du joueur distant.
	remote_target_position = pos
	remote_target_yaw = yaw
	remote_target_pitch = camera_pitch
	_apply_slide_shape(slide)
	_relay_transform(pos, yaw, camera_pitch, slide)

@rpc("any_peer", "call_remote", "unreliable_ordered")
func relay_transform(pos: Vector3, yaw: float, camera_pitch: float, slide: bool, owner_id: int) -> void:
	if multiplayer.get_remote_sender_id() != 1:
		return
	if owner_id == get_multiplayer_authority():
		remote_target_position = pos
		remote_target_yaw = yaw
		remote_target_pitch = camera_pitch
		_apply_slide_shape(slide)

@rpc("any_peer", "call_remote", "reliable")
func force_position(pos: Vector3) -> void:
	if multiplayer.get_remote_sender_id() != 1:
		return
	global_position = pos
	velocity = Vector3.ZERO

func _try_shoot() -> void:
	if is_reloading or fire_cooldown > 0.0 or health <= 0 or frozen or not fire_allowed or ui_blocking:
		return
	if ammo <= 0:
		if reserve_ammo <= 0:
			fire_cooldown = 0.3
			_play_2d("empty", -6.0)
		else:
			_start_reload()
		return

	var weapon := wd()
	ammo -= 1
	ammo_changed.emit(ammo, reserve_ammo)
	fire_cooldown = float(weapon["delay"])
	shot_pending = true

	_play_2d(String(WeaponDB.SHOT_SOUNDS[weapon_id]), -3.0, randf_range(0.95, 1.05))
	recoil = minf(float(weapon["recoil"]), 2.0)
	camera_kick = minf(camera_kick + float(weapon["recoil"]), 4.0)
	_show_muzzle_flash()
	_eject_shell()

func _show_muzzle_flash() -> void:
	if not is_instance_valid(weapon_flash):
		return
	weapon_flash.rotation.z = randf() * TAU
	var flash_scale := randf_range(0.8, 1.3) * float(wd()["flash"])
	weapon_flash.scale = Vector3(flash_scale, flash_scale, flash_scale)
	weapon_flash.visible = true
	if is_instance_valid(muzzle_light):
		muzzle_light.visible = true
	flash_timer = 0.05

func _perform_shot_raycast() -> void:
	if not is_instance_valid(camera):
		push_warning("Tir annulé : caméra du joueur introuvable.")
		return

	# Le rayon est calculé dans _physics_process pour éviter l'accès
	# à l'espace physique depuis un événement d'entrée.
	var weapon := wd()
	shot_seq += 1
	var pellets := int(weapon["pellets"])
	var spread := 0.0 if zoomed else float(weapon["spread"])
	var cam_basis := camera.global_transform.basis
	var ray_origin: Vector3 = camera.global_position
	var space := get_world_3d().direct_space_state
	var hits_by_target: Dictionary = {}
	var own_rids := hitbox_rids()

	for i in range(pellets):
		var direction: Vector3 = -cam_basis.z
		if spread > 0.0:
			direction = (direction + cam_basis.x * randf_range(-spread, spread) + cam_basis.y * randf_range(-spread, spread)).normalized()
		var ray_end: Vector3 = ray_origin + direction * 150.0
		var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
		query.exclude = own_rids
		query.collide_with_bodies = true
		query.collide_with_areas = false
		query.collision_mask = LAYER_WORLD | LAYER_HITBOX
		var hit: Dictionary = space.intersect_ray(query)
		if hit.is_empty():
			pending_tracers.append(ray_end)
			if i == 0:
				_broadcast_shot_fx(ray_end, Vector3.UP, -1)
			continue

		var point: Vector3 = hit["position"]
		var normal: Vector3 = hit["normal"]
		var collider: Object = hit.get("collider")
		var target_player: Object = collider.get_meta("player") if collider != null and collider.has_meta("player") else null
		var is_player_hit: bool = target_player != null and target_player != self
		var kind := 1 if is_player_hit else 0
		pending_tracers.append(point)
		_spawn_impact(point, normal, kind, pellets > 1)
		if i == 0:
			_broadcast_shot_fx(point, normal, kind)
		if is_player_hit and target_player.team != team:
			var target_id: int = target_player.get_multiplayer_authority()
			if target_id != get_multiplayer_authority():
				var zone: int = int(collider.get_meta("zone"))
				var key := target_id * 10 + zone
				if hits_by_target.has(key):
					hits_by_target[key]["count"] += 1
				else:
					hits_by_target[key] = {"count": 1, "point": point, "target": target_id, "zone": zone}

	for key in hits_by_target:
		var info: Dictionary = hits_by_target[key]
		var target_id: int = info["target"]
		hit_confirmed.emit(int(info["zone"]))
		# Le serveur valide le tir (arme, cadence, distance, ligne de vue) avant les dégâts.
		if multiplayer.is_server():
			get_parent().server_process_hit(get_multiplayer_authority(), int(target_id), info["point"], weapon_id, int(info["count"]), shot_seq)
		else:
			rpc_id(1, "request_damage", int(target_id), info["point"], weapon_id, int(info["count"]), shot_seq)

# ---------- Effets de tir ----------

func _broadcast_shot_fx(end_point: Vector3, normal: Vector3, kind: int) -> void:
	if not multiplayer.has_multiplayer_peer():
		return
	if multiplayer.is_server():
		_server_send("remote_shot_fx", [end_point, normal, kind])
	else:
		rpc_id(1, "relay_shot_fx", end_point, normal, kind)

@rpc("any_peer", "call_remote", "unreliable")
func relay_shot_fx(end_point: Vector3, normal: Vector3, kind: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	_play_remote_fx(end_point, normal, kind)
	_server_send("remote_shot_fx", [end_point, normal, kind])

@rpc("any_peer", "call_remote", "unreliable")
func remote_shot_fx(end_point: Vector3, normal: Vector3, kind: int) -> void:
	if multiplayer.get_remote_sender_id() != 1:
		return
	_play_remote_fx(end_point, normal, kind)

func _play_remote_fx(end_point: Vector3, normal: Vector3, kind: int) -> void:
	if is_multiplayer_authority():
		return
	_show_muzzle_flash()
	_eject_shell()
	if rig != null:
		rig.kick()
	var from: Vector3 = muzzle.global_position if is_instance_valid(muzzle) else global_position
	_play_3d(String(WeaponDB.SHOT_SOUNDS[weapon_id]), from, 0.0, randf_range(0.95, 1.05))
	_spawn_tracer(from, end_point)
	if kind >= 0:
		_spawn_impact(end_point, normal, kind)

func _spawn_tracer(from: Vector3, to: Vector3) -> void:
	var parent := get_parent()
	var length := from.distance_to(to)
	if parent == null or length < 0.5:
		return
	if _tracer_mesh == null:
		_tracer_mat = StandardMaterial3D.new()
		_tracer_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_tracer_mat.albedo_color = Color(1.0, 0.85, 0.45)
		_tracer_mesh = BoxMesh.new()
		_tracer_mesh.size = Vector3(0.012, 0.012, 1.0)
		_tracer_mesh.material = _tracer_mat
	var tracer := MeshInstance3D.new()
	tracer.mesh = _tracer_mesh
	tracer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(tracer)
	var dir := (to - from).normalized()
	var up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	# Étirement dans le repère LOCAL de la traînée (et non dans le repère du monde).
	var tracer_basis := Basis.looking_at(dir, up) * Basis.from_scale(Vector3(1, 1, length))
	tracer.global_transform = Transform3D(tracer_basis, (from + to) * 0.5)
	# La traînée s'amincit puis disparaît (pas de matériau transparent par balle).
	var tween := tracer.create_tween()
	tween.tween_property(tracer, "scale", Vector3(0.0, 0.0, length), 0.09)
	tween.tween_callback(tracer.queue_free)

func _chip_mesh(kind: int) -> BoxMesh:
	if not _chip_meshes.has(kind):
		var chip := BoxMesh.new()
		chip.size = Vector3(0.05, 0.05, 0.05)
		var chip_material := StandardMaterial3D.new()
		chip_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		chip_material.albedo_color = Color(0.85, 0.12, 0.10) if kind == 1 else Color(1.0, 0.78, 0.35)
		chip.material = chip_material
		_chip_meshes[kind] = chip
	return _chip_meshes[kind]

func _spawn_impact(point: Vector3, normal: Vector3, kind: int, light: bool = false) -> void:
	var parent := get_parent()
	if parent == null:
		return
	if not light:
		_play_3d("impact", point, -6.0, randf_range(0.85, 1.15))
	var burst := CPUParticles3D.new()
	burst.one_shot = true
	burst.emitting = false
	burst.amount = 14 if kind == 1 else 10
	if light:
		burst.amount = 5
	burst.lifetime = 0.45
	burst.explosiveness = 1.0
	burst.direction = normal
	burst.spread = 55.0
	burst.initial_velocity_min = 2.0
	burst.initial_velocity_max = 5.0
	burst.gravity = Vector3(0, -9.0, 0)
	burst.mesh = _chip_mesh(kind)
	parent.add_child(burst)
	burst.global_position = point + normal * 0.02
	burst.restart()
	burst.emitting = true
	get_tree().create_timer(1.2).timeout.connect(func():
		if is_instance_valid(burst):
			burst.queue_free()
	)

	if kind == 0:
		if _hole_mesh == null:
			_hole_mat = StandardMaterial3D.new()
			_hole_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_hole_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			_hole_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			_hole_mat.albedo_texture = _bullet_hole_texture()
			_hole_mesh = QuadMesh.new()
			_hole_mesh.size = Vector2(0.14, 0.14)
			_hole_mesh.material = _hole_mat
		# Nombre d'impacts limité : les plus anciens disparaissent en premier.
		while _holes.size() >= MAX_HOLES:
			var oldest = _holes.pop_front()
			if is_instance_valid(oldest):
				oldest.queue_free()
		var hole := MeshInstance3D.new()
		hole.mesh = _hole_mesh
		hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(hole)
		_holes.append(hole)
		hole.global_position = point + normal * 0.012
		var up := Vector3.UP if absf(normal.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
		hole.look_at(hole.global_position - normal, up)
		var tween := hole.create_tween()
		tween.tween_interval(8.0)
		tween.tween_property(hole, "scale", Vector3.ZERO, 1.5)
		tween.tween_callback(hole.queue_free)

@rpc("any_peer", "call_remote", "reliable")
func request_damage(target_id: int, hit_point: Vector3, used_weapon: int, hits: int, seq: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	get_parent().server_process_hit(get_multiplayer_authority(), target_id, hit_point, used_weapon, hits, seq)

@rpc("any_peer", "call_local", "reliable")
func receive_health(value: int, attacker_id: int) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != 0 and sender != 1:
		return
	if value < health:
		damaged.emit(attacker_id)
		if rig != null:
			rig.flinch()
	health = value
	health_changed.emit(health)
	if health <= 0:
		input_enabled = false

@rpc("any_peer", "call_local", "reliable")
func receive_death(killer_id: int) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != 0 and sender != 1:
		return
	health = 0
	input_enabled = false
	is_reloading = false
	_set_zoom(false)
	collision_layer = 0
	collision_mask = 0
	set_hitboxes_enabled(false)
	if rig != null and not is_multiplayer_authority():
		rig.die()          # les autres voient le personnage tomber
		if is_instance_valid(label_3d):
			label_3d.visible = false
	else:
		visible = false
	player_killed.emit(killer_id, get_multiplayer_authority())

@rpc("any_peer", "call_local", "reliable")
func receive_respawn(new_health: int, new_position: Vector3, yaw: float, primary_id: int) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != 0 and sender != 1:
		return
	health = new_health
	_end_slide()
	slide_cooldown = 0.0
	is_reloading = false
	fire_cooldown = 0.0
	_set_zoom(false)
	if _valid_weapon(primary_id):
		apply_loadout(primary_id)
	global_position = new_position
	rotation.y = yaw
	pitch = 0.0
	if is_instance_valid(camera):
		camera.rotation.x = 0.0
	remote_target_position = new_position
	remote_target_yaw = yaw
	remote_target_pitch = 0.0
	last_accepted_pos = new_position
	last_accepted_time = Time.get_ticks_msec() / 1000.0
	velocity = Vector3.ZERO
	visible = true
	collision_layer = LAYER_PLAYER
	collision_mask = LAYER_WORLD | LAYER_PLAYER
	set_hitboxes_enabled(true)
	if rig != null:
		rig.revive()
	if is_instance_valid(label_3d):
		label_3d.visible = not is_multiplayer_authority()
	if is_multiplayer_authority():
		input_enabled = true
	health_changed.emit(health)

func _start_reload() -> void:
	var mag_size := int(wd()["mag"])
	if is_reloading or ammo == mag_size or reserve_ammo <= 0:
		return
	_set_zoom(false)
	is_reloading = true
	_play_2d("reload", -4.0)
	_broadcast_reload(float(wd()["reload"]))
	reload_total = float(wd()["reload"])
	reload_timer = reload_total

func _finish_reload() -> void:
	var needed := int(wd()["mag"]) - ammo
	var loaded: int = mini(needed, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	is_reloading = false
	ammo_changed.emit(ammo, reserve_ammo)
