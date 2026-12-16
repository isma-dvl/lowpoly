extends RefCounted
# Décor 3D de l'écran de démarrage : la carte choisie en arrière-plan et le personnage du joueur
# (arme, chapeau, couleur) qui tourne lentement. Sert aussi d'aperçu en direct de la personnalisation.

const MapLoader = preload("res://scripts/map_loader.gd")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")

var root: Node3D
var camera: Camera3D
var map: Node3D
var character: Node3D
var stage_origin := Vector3.ZERO
var base_yaw := 0.0
var time := 0.0
var current_map_id := ""
var weapon_id := 0
var accent := 0
var hat := ""

func start(parent: Node, info: Dictionary, weapon: int, accent_index: int, hat_name: String) -> void:
	weapon_id = weapon
	accent = accent_index
	hat = hat_name
	root = Node3D.new()
	root.name = "MenuBackdrop"
	parent.add_child(root)
	camera = Camera3D.new()
	camera.fov = 48.0
	camera.near = 0.05
	root.add_child(camera)
	camera.make_current()
	show_map(info)

func stop() -> void:
	if is_instance_valid(root):
		root.get_parent().remove_child(root)
		root.queue_free()
	root = null
	map = null
	character = null
	current_map_id = ""

func is_active() -> bool:
	return root != null and is_instance_valid(root)

func show_map(info: Dictionary) -> void:
	if not is_active() or info.is_empty() or info["id"] == current_map_id:
		return
	current_map_id = info["id"]
	if is_instance_valid(map):
		root.remove_child(map)
		map.queue_free()
	if is_instance_valid(character):
		root.remove_child(character)
		character.queue_free()
	map = MapLoader.instantiate_map(info)
	if map == null:
		return
	root.add_child(map)
	# Lieu de la scène : marqueur "menu_spot" de la carte, sinon un point d'apparition.
	var spawns := MapLoader.spawns_of(map)
	var spawn := MapLoader.spawn_for(spawns, 0, 2, 5)
	stage_origin = map.get_meta("menu_spot", spawn["pos"])
	stage_origin.y = 0.0
	base_yaw = float(map.get_meta("menu_yaw", spawn["yaw"]))
	character = PLAYER_SCENE.instantiate()
	character.name = "MenuCharacter"
	character.set_multiplayer_authority(2)   # personnage "vu de l'extérieur" : corps visible, arme en main
	character.team = 0
	character.primary = weapon_id
	character.position = stage_origin
	character.rotation.y = base_yaw
	root.add_child(character)
	character.set_process(false)
	character.set_physics_process(false)
	if character.label_3d != null:
		character.label_3d.visible = false
	character.apply_customization(accent, hat)
	# lumières de mise en scène : contre-jour turquoise et lumière d'appoint chaude
	var rim := OmniLight3D.new()
	rim.light_color = Color(0.25, 0.9, 0.9)
	rim.light_energy = 2.2
	rim.omni_range = 6.0
	rim.position = stage_origin + Vector3(-1.6, 2.4, 1.6)
	root.add_child(rim)
	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.85, 0.65)
	fill.light_energy = 1.2
	fill.omni_range = 7.0
	fill.position = stage_origin + Vector3(1.8, 1.8, -2.6)
	root.add_child(fill)
	update(0.0)

# Met à jour l'arme, la couleur et le chapeau montrés (aperçu en direct).
func set_loadout(weapon: int, accent_index: int, hat_name: String) -> void:
	weapon_id = weapon
	accent = accent_index
	hat = hat_name
	if is_instance_valid(character):
		character.apply_customization(accent_index, hat_name)
		if character.weapon_id != weapon:
			character.apply_loadout(weapon)

func update(delta: float) -> void:
	if not is_active() or not is_instance_valid(character) or character.rig == null:
		return
	time += delta
	# le personnage tourne lentement sur lui-même ; la caméra reste de trois quarts face à lui
	var yaw := base_yaw + sin(time * 0.35) * 0.45
	character.rotation.y = yaw
	character.rig.update(delta, 0.0, 7.0, 10.5, false, false, 0.05)
	var forward := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var side := Vector3(forward.z, 0.0, -forward.x)
	var eye := stage_origin + forward * 3.4 + side * 0.4 + Vector3(0, 1.45 + sin(time * 0.3) * 0.05, 0)
	# la cible est décalée : le personnage apparaît à droite de l'écran, le menu occupe la gauche
	var focus := stage_origin + Vector3(0, 1.05, 0)
	camera.look_at_from_position(eye, focus, Vector3.UP)
	var right := camera.global_transform.basis.x
	camera.look_at_from_position(eye, focus - right * 1.05, Vector3.UP)
