extends SceneTree
# Vue à la première personne : ce que voit le joueur (arme, bras, rechargement), sur un petit décor de test.
#   tools/preview_firstperson.sh

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const AssetsLib = preload("res://scripts/assets.gd")
const SHOTS := [
	{"name": "fusil_assaut", "weapon": 0}, {"name": "smg", "weapon": 1}, {"name": "pompe", "weapon": 2},
	{"name": "sniper", "weapon": 3}, {"name": "pistolet", "weapon": 4},
	{"name": "recharge", "weapon": 0, "reload": true}, {"name": "tir", "weapon": 1, "fire": true}
]
var started := false

func _process(_delta: float) -> bool:
	if not started:
		started = true
		run()
	return false

func run() -> void:
	RenderingServer.set_default_clear_color(Color(0.45, 0.62, 0.80))
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.45, 0.62, 0.80)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.75, 0.80, 0.9)
	environment.ambient_light_energy = 0.6
	var world_env := WorldEnvironment.new()
	world_env.environment = environment
	root.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.light_energy = 1.3
	root.add_child(sun)
	# sol + décor (modèles du projet)
	var ground := StaticBody3D.new()
	var ground_mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(60, 1, 60)
	ground_mesh.mesh = box
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.55, 0.60, 0.55)
	ground_mesh.material_override = ground_mat
	ground.add_child(ground_mesh)
	var ground_shape := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(60, 1, 60)
	ground_shape.shape = shape
	ground.add_child(ground_shape)
	ground.position.y = -0.5
	root.add_child(ground)
	for entry in [["props/crate.glb", Vector3(1.6, 0, -5.0)], ["props/barrel.glb", Vector3(-1.4, 0, -6.5)], ["props/crate.glb", Vector3(-3.5, 0, -9.0)]]:
		var prop := AssetsLib.load_model(entry[0])
		prop.position = entry[1]
		root.add_child(prop)

	var out_dir := ProjectSettings.globalize_path("res://tools/previews")
	DirAccess.make_dir_recursive_absolute(out_dir)
	for shot in SHOTS:
		var player = PLAYER_SCENE.instantiate()
		player.name = "FPPreview"
		player.primary = shot["weapon"]
		player.team = 0
		player.position = Vector3(0, 0.05, 0)
		root.add_child(player)
		await create_timer(0.4).timeout
		player.set_input_enabled(true)
		player.fire_allowed = true
		player.frozen = false
		if shot.get("reload", false):
			player.ammo = 8
			player._start_reload()
			await create_timer(0.55).timeout
		elif shot.get("fire", false):
			player.fire_cooldown = 0.0
			player._try_shoot()
			await create_timer(0.02).timeout
		else:
			await create_timer(0.5).timeout
		var image: Image = root.get_texture().get_image()
		image.save_png("%s/fp_%s.png" % [out_dir, shot["name"]])
		print("OK fp ", shot["name"])
		root.remove_child(player)
		player.queue_free()
		await create_timer(0.1).timeout
	quit()
