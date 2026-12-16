extends SceneTree
# Aperçu du personnage en situation : le vrai joueur du jeu, vu comme les autres joueurs le voient.
# Option "--hitboxes" : affiche les boîtes de dégâts (tête rouge, torse jaune, jambes vertes).
#   tools/preview_poses.sh            ou   tools/preview_poses.sh --hitboxes

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const POSES := [
	{"name": "immobile", "team": 0, "weapon": 0, "hat": "cowboy", "accent": 0, "speed": 0.0, "pitch": 0.0},
	{"name": "course", "team": 1, "weapon": 1, "hat": "cap", "accent": 1, "speed": 7.0, "pitch": 0.0},
	{"name": "sprint", "team": 0, "weapon": 2, "hat": "helmet", "accent": 2, "speed": 10.5, "pitch": -0.2},
	{"name": "glissade", "team": 1, "weapon": 4, "hat": "party", "accent": 3, "speed": 10.5, "pitch": 0.0, "slide": true},
	{"name": "vise_haut", "team": 0, "weapon": 3, "hat": "crown", "accent": 4, "speed": 0.0, "pitch": 0.6},
	{"name": "mort", "team": 1, "weapon": 0, "hat": "viking", "accent": 5, "speed": 0.0, "pitch": 0.0, "dead": true},
	{"name": "recharge", "team": 0, "weapon": 1, "hat": "top_hat", "accent": 1, "speed": 0.0, "pitch": 0.0, "reload": 0.45}
]
var started := false

func _process(_delta: float) -> bool:
	if not started:
		started = true
		run()
	return false

func run() -> void:
	var show_hitboxes := OS.get_cmdline_user_args().has("--hitboxes")
	RenderingServer.set_default_clear_color(Color(0.17, 0.20, 0.25))
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.17, 0.20, 0.25)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.75, 0.80, 0.9)
	environment.ambient_light_energy = 0.6
	var world_env := WorldEnvironment.new()
	world_env.environment = environment
	root.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -35, 0)
	sun.light_energy = 1.2
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := BoxMesh.new()
	plane.size = Vector3(8, 0.05, 8)
	ground.mesh = plane
	ground.position.y = -0.025
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.30, 0.34, 0.38)
	ground.material_override = ground_mat
	root.add_child(ground)
	var camera := Camera3D.new()
	camera.fov = 32.0
	root.add_child(camera)

	var out_dir := ProjectSettings.globalize_path("res://tools/previews")
	DirAccess.make_dir_recursive_absolute(out_dir)
	for pose in POSES:
		var player = PLAYER_SCENE.instantiate()
		player.name = "Preview"
		player.set_multiplayer_authority(2)   # joueur "distant" : modèle visible, arme dans les mains
		player.team = pose["team"]
		player.primary = pose["weapon"]
		root.add_child(player)
		player.remote_target_position = player.global_position
		player.set_process(false)
		player.set_physics_process(false)
		player.apply_customization(pose["accent"], pose["hat"])
		var rig = player.rig
		if pose.get("slide", false):
			player._apply_slide_shape(true)
		if pose.get("dead", false):
			player.rig.die()
		if pose.has("reload"):
			player._start_remote_reload(3.0)
		if show_hitboxes:
			_add_hitbox_gizmos(player)
		# on laisse l'animation se mettre en place (fondus) pendant ~1 s
		for i in range(70):
			if pose.has("reload") and i == 40:
				player.tp_reload_timer = 3.0 * (1.0 - float(pose["reload"]))
			if pose.has("reload"):
				player._update_remote_reload(1.0 / 60.0)
			rig.update(1.0 / 60.0, pose["speed"], 7.0, 10.5, pose.get("slide", false), false, pose["pitch"])
			await process_frame
		var center := Vector3(0, 0.95, 0)
		camera.look_at_from_position(center + Vector3(2.0, 0.9, -3.6), center, Vector3.UP)
		await process_frame
		await process_frame
		await process_frame
		var image: Image = root.get_texture().get_image()
		image.save_png("%s/pose_%s%s.png" % [out_dir, pose["name"], "_hitboxes" if show_hitboxes else ""])
		print("OK pose ", pose["name"])
		root.remove_child(player)
		player.queue_free()
	quit()

func _add_hitbox_gizmos(player: Node) -> void:
	var colors := [Color(1.0, 0.15, 0.15, 0.45), Color(1.0, 0.9, 0.1, 0.40), Color(0.2, 1.0, 0.3, 0.40)]
	for box in player.hitboxes:
		var shape_node: CollisionShape3D = box.get_child(0)
		var gizmo := MeshInstance3D.new()
		if shape_node.shape is SphereShape3D:
			var sphere := SphereMesh.new()
			sphere.radius = shape_node.shape.radius
			sphere.height = shape_node.shape.radius * 2.0
			gizmo.mesh = sphere
		else:
			var cube := BoxMesh.new()
			cube.size = shape_node.shape.size
			gizmo.mesh = cube
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = colors[int(box.get_meta("zone"))]
		gizmo.material_override = material
		box.add_child(gizmo)
