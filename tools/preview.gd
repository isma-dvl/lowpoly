extends SceneTree
# Génère des planches d'aperçu (4 angles) de modèles .glb avec le moteur Godot lui-même.
# Utilisation : voir tools/preview.sh
#   godot --path <projet> --rendering-driver opengl3 --resolution 800x600 --script tools/preview.gd -- weapons/assault_rifle.glb props/crate.glb

const AssetsLib = preload("res://scripts/assets.gd")
const VIEWS := [
	{"name": "3/4 avant", "yaw": 150.0, "pitch": 18.0},
	{"name": "profil", "yaw": 90.0, "pitch": 8.0},
	{"name": "3/4 arrière", "yaw": 30.0, "pitch": 18.0},
	{"name": "dessus", "yaw": 0.0, "pitch": 80.0}
]
var started := false

func _process(_delta: float) -> bool:
	if not started:
		started = true
		run()
	return false

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		print("Aucun modèle indiqué.")
		quit(1)
		return
	RenderingServer.set_default_clear_color(Color(0.17, 0.20, 0.25))
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.17, 0.20, 0.25)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.75, 0.80, 0.9)
	environment.ambient_light_energy = 0.55
	var world_env := WorldEnvironment.new()
	world_env.environment = environment
	root.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -35, 0)
	sun.light_energy = 1.3
	root.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, 150, 0)
	fill.light_energy = 0.5
	root.add_child(fill)
	var camera := Camera3D.new()
	camera.fov = 35.0
	root.add_child(camera)

	var out_dir := ProjectSettings.globalize_path("res://tools/previews")
	DirAccess.make_dir_recursive_absolute(out_dir)
	for relative in args:
		var model := AssetsLib.load_model(relative)
		if model == null:
			print("INTROUVABLE : ", relative)
			continue
		root.add_child(model)
		_add_marker_gizmos(model)
		var bounds := AssetsLib.bounds_of(model)
		var center := bounds.get_center()
		var radius := maxf(bounds.size.length() * 0.5, 0.05)
		var distance := radius / sin(deg_to_rad(camera.fov * 0.5)) * 0.98
		var shots: Array = []
		for view in VIEWS:
			var yaw := deg_to_rad(float(view["yaw"]))
			var pitch := deg_to_rad(float(view["pitch"]))
			var direction := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
			camera.look_at_from_position(center + direction * distance, center, Vector3.UP)
			await process_frame
			await process_frame
			await process_frame
			var shot: Image = root.get_texture().get_image()
			shot.convert(Image.FORMAT_RGBA8)
			shots.append(shot)
		var size: Vector2i = shots[0].get_size()
		var sheet := Image.create(size.x * 2, size.y * 2, false, Image.FORMAT_RGBA8)
		for i in range(shots.size()):
			sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, size), Vector2i((i % 2) * size.x, (i / 2) * size.y))
		var file_name := relative.get_file().get_basename() + ".png"
		sheet.save_png(out_dir + "/" + file_name)
		print("OK ", relative, " -> tools/previews/", file_name, "  taille ", snappedf(bounds.size.x, 0.01), " x ", snappedf(bounds.size.y, 0.01), " x ", snappedf(bounds.size.z, 0.01), " m")
		root.remove_child(model)
		model.queue_free()
	quit()

# Petites sphères magenta sur les points d'accroche (noeuds vides) pour les vérifier à l'oeil.
func _add_marker_gizmos(node: Node) -> void:
	for child in node.get_children():
		if child is Node3D and not (child is MeshInstance3D) and child.get_child_count() == 0:
			var gizmo := MeshInstance3D.new()
			var ball := SphereMesh.new()
			ball.radius = 0.012
			ball.height = 0.024
			ball.radial_segments = 8
			ball.rings = 4
			gizmo.mesh = ball
			var material := StandardMaterial3D.new()
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			material.albedo_color = Color(1.0, 0.1, 0.8)
			material.no_depth_test = true
			gizmo.material_override = material
			child.add_child(gizmo)
		_add_marker_gizmos(child)
