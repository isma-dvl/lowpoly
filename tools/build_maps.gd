extends SceneTree
# Assemble les cartes (scènes Godot) à partir des props 3D et de blocs texturés.
#   tools/build_maps.sh          -> écrit maps/<id>/map.tscn
# Une carte est une scène normale : on peut ensuite l'ouvrir dans l'éditeur Godot, déplacer
# des props, en ajouter, etc. Les points d'apparition sont les Marker3D "Spawn_A_n" / "Spawn_B_n".

var started := false
var scene_root: Node3D
var counters: Dictionary = {}
var materials: Dictionary = {}
var blocks_node: Node3D
var props_node: Node3D
var lights_node: Node3D
var spawns_node: Node3D

func _process(_delta: float) -> bool:
	if not started:
		started = true
		run()
	return false

func run() -> void:
	for map_id in ["arena", "warehouse", "ruins"]:
		_build(map_id)
	quit()

# ------------------------------------------------------------------ outils

func _name(prefix: String) -> String:
	counters[prefix] = int(counters.get(prefix, 0)) + 1
	return "%s_%02d" % [prefix, counters[prefix]]

func _own(node: Node, parent: Node) -> void:
	parent.add_child(node)
	node.owner = scene_root

func _material(texture: String, color: Color, scale: float) -> StandardMaterial3D:
	var key := "%s|%s|%s" % [texture, color.to_html(), scale]
	if not materials.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_texture = load("res://assets/textures/%s.png" % texture)
		material.albedo_color = color
		material.roughness = 0.92
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
		material.uv1_scale = Vector3(scale, scale, scale)
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		materials[key] = material
	return materials[key]

# Bloc plein (sol, mur, plateforme) : maillage + collision.
func _block(block_name: String, pos: Vector3, size: Vector3, material: Material, rotation_deg: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = block_name
	body.position = pos
	body.rotation_degrees = rotation_deg
	_own(body, blocks_node)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	_own(mesh_instance, body)
	var shape_node := CollisionShape3D.new()
	shape_node.name = "Shape"
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	_own(shape_node, body)
	return body

# Rampe : dalle inclinée dont la face supérieure relie `bottom` à `top`.
func _ramp(ramp_name: String, bottom: Vector3, top: Vector3, width: float, material: Material) -> void:
	var thickness := 0.4
	var along := top - bottom
	var forward := along.normalized()
	var side := Vector3(-forward.z, 0.0, forward.x).normalized()
	var normal := side.cross(forward).normalized()
	var orientation := Basis(forward, normal, forward.cross(normal))
	var center := (bottom + top) * 0.5 - normal * (thickness / 2.0)
	var body := _block(ramp_name, center, Vector3(along.length(), thickness, width), material)
	body.basis = orientation

func _prop(file: String, pos: Vector3, yaw_deg: float = 0.0, scale: float = 1.0) -> void:
	var scene: PackedScene = load("res://assets/props/%s.glb" % file)
	var instance: Node3D = scene.instantiate()
	instance.name = _name(file)
	instance.position = pos
	instance.rotation_degrees.y = yaw_deg
	instance.scale = Vector3.ONE * scale
	_own(instance, props_node)

# Quatre copies (symétrie du terrain) : (x,z), (-x,-z), (x,-z), (-x,z).
func _quad(file: String, x: float, z: float, yaw: float = 0.0, y: float = 0.0, scale: float = 1.0) -> void:
	_prop(file, Vector3(x, y, z), yaw, scale)
	_prop(file, Vector3(-x, y, -z), yaw + 180.0, scale)
	if absf(x) > 0.01 and absf(z) > 0.01:
		_prop(file, Vector3(x, y, -z), -yaw, scale)
		_prop(file, Vector3(-x, y, z), 180.0 - yaw, scale)

func _light(pos: Vector3, color: Color, energy: float, light_range: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.name = _name("Lamp")
	lamp.position = pos
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = light_range
	_own(lamp, lights_node)

# Cinq points d'apparition par équipe, face à face.
func _spawns(spawn_x: float) -> void:
	for team in range(2):
		for i in range(5):
			var marker := Marker3D.new()
			marker.name = "Spawn_%s_%d" % ["A" if team == 0 else "B", i + 1]
			marker.position = Vector3(-spawn_x if team == 0 else spawn_x, 0.15, (i - 2) * 4.0)
			marker.rotation_degrees.y = -90.0 if team == 0 else 90.0
			_own(marker, spawns_node)

func _new_map(map_id: String, display_name: String, description: String, env: Dictionary) -> void:
	counters.clear()
	scene_root = Node3D.new()
	scene_root.name = map_id.capitalize()
	scene_root.set_meta("map_name", display_name)
	scene_root.set_meta("map_description", description)
	var world_env := WorldEnvironment.new()
	world_env.name = "Environment"
	var environment := Environment.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = env["sky_top"]
	sky_material.sky_horizon_color = env["sky_horizon"]
	sky_material.ground_horizon_color = env["sky_horizon"]
	sky_material.ground_bottom_color = env["ground"]
	var sky := Sky.new()
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = env["ambient"]
	environment.ambient_light_energy = env["ambient_energy"]
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = environment
	_own(world_env, scene_root)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = env["sun_rot"]
	sun.light_energy = env["sun_energy"]
	sun.shadow_enabled = true
	_own(sun, scene_root)
	blocks_node = Node3D.new(); blocks_node.name = "Blocks"; _own(blocks_node, scene_root)
	props_node = Node3D.new(); props_node.name = "Props"; _own(props_node, scene_root)
	lights_node = Node3D.new(); lights_node.name = "Lights"; _own(lights_node, scene_root)
	spawns_node = Node3D.new(); spawns_node.name = "Spawns"; _own(spawns_node, scene_root)

func _save(map_id: String) -> void:
	DirAccess.make_dir_recursive_absolute("res://maps/%s" % map_id)
	var scene := PackedScene.new()
	var result := scene.pack(scene_root)
	if result != OK:
		print("ERREUR pack ", map_id, " : ", result)
	var path := "res://maps/%s/map.tscn" % map_id
	var save_result := ResourceSaver.save(scene, path)
	print("OK ", path, "  (", counters.size(), " types de props, sauvegarde ", save_result, ")")
	scene_root.free()
	materials.clear()

func _shell(size: Vector2, wall_h: float, floor_mat: Material, wall_mat: Material) -> void:
	_block("Floor", Vector3(0, -0.5, 0), Vector3(size.x, 1, size.y), floor_mat)
	_block("WallNorth", Vector3(0, wall_h / 2.0, -size.y / 2.0), Vector3(size.x, wall_h, 1), wall_mat)
	_block("WallSouth", Vector3(0, wall_h / 2.0, size.y / 2.0), Vector3(size.x, wall_h, 1), wall_mat)
	_block("WallEast", Vector3(size.x / 2.0, wall_h / 2.0, 0), Vector3(1, wall_h, size.y), wall_mat)
	_block("WallWest", Vector3(-size.x / 2.0, wall_h / 2.0, 0), Vector3(1, wall_h, size.y), wall_mat)

# ------------------------------------------------------------------ cartes

func _build(map_id: String) -> void:
	match map_id:
		"arena":
			_build_arena()
		"warehouse":
			_build_warehouse()
		"ruins":
			_build_ruins()
	_save(map_id)

func _build_arena() -> void:
	_new_map("arena", "Arène", "Cour industrielle symétrique : conteneurs, murets et sacs de sable. Combats équilibrés.", {
		"sky_top": Color(0.10, 0.22, 0.42), "sky_horizon": Color(0.55, 0.68, 0.80), "ground": Color(0.10, 0.12, 0.15),
		"ambient": Color(0.62, 0.72, 0.85), "ambient_energy": 0.55, "sun_energy": 1.05, "sun_rot": Vector3(-52, -28, 0)})
	_shell(Vector2(42, 42), 4.0, _material("concrete", Color(0.40, 0.45, 0.50), 0.25), _material("panel", Color(0.42, 0.55, 0.68), 0.25))
	# centre : conteneur en travers, caisses aux extrémités
	_prop("container_blue", Vector3(0, 0, 0), 90.0)
	_prop("crate", Vector3(-4.4, 0, 0.3), 12.0)
	_prop("crate", Vector3(4.4, 0, -0.3), -8.0)
	_prop("crate", Vector3(-4.4, 1.2, 0.3), 30.0)
	_prop("crate", Vector3(4.4, 1.2, -0.3), -20.0)
	# couverts à hauteur de poitrine de chaque quart de terrain
	_quad("low_wall", 7.0, 7.0, 0.0)
	_quad("sandbags", 11.5, 7.0, 90.0)
	_quad("barrier", 2.0, 14.0, 90.0)
	_quad("barrier", 0.0, 14.0, 90.0)
	_quad("low_wall", 13.5, 0.0, 90.0)
	_quad("container_orange", 11.5, 15.0, 0.0)
	_quad("crate", 16.0, 12.0, 15.0)
	_quad("crate", 16.0, 13.3, -10.0, 0.0, 0.8)
	_quad("barrel", 14.8, 14.6)
	_quad("barrel", 14.0, 15.4)
	_quad("barrel", 3.0, 10.0)
	_quad("barrel", 4.1, 10.6)
	_quad("column", 17.0, 17.0)
	_quad("lamp_post", 19.5, 11.0, 180.0)
	scene_root.set_meta("menu_spot", Vector3(-12.0, 0.0, 2.5))
	scene_root.set_meta("menu_yaw", PI / 2.0)
	_spawns(17.5)

func _build_warehouse() -> void:
	_new_map("warehouse", "Entrepôt de nuit", "Long entrepôt éclairé aux néons : étagères, conteneurs et couloirs étroits.", {
		"sky_top": Color(0.03, 0.04, 0.10), "sky_horizon": Color(0.16, 0.13, 0.20), "ground": Color(0.05, 0.05, 0.07),
		"ambient": Color(0.55, 0.50, 0.62), "ambient_energy": 0.95, "sun_energy": 0.5, "sun_rot": Vector3(-60, 40, 0)})
	_shell(Vector2(56, 32), 5.0, _material("concrete", Color(0.45, 0.46, 0.50), 0.25), _material("metal", Color(0.58, 0.44, 0.36), 0.25))
	# rangées d'étagères
	for x in [-9.0, 9.0]:
		for z in [-9.5, -6.5, -3.5, 3.5, 6.5, 9.5]:
			_prop("shelf", Vector3(x, 0, z), 90.0)
	# centre : conteneurs et palettes
	_prop("container_green", Vector3(0, 0, -9), 90.0)
	_prop("container_red", Vector3(0, 0, 9), 90.0)
	_prop("pallet_boxes", Vector3(-0.8, 0, 0.3), 8.0)
	_prop("pallet_boxes", Vector3(0.9, 0, -0.4), -12.0)
	# flancs
	for sx in [-1.0, 1.0]:
		_prop("pallet_boxes", Vector3(sx * 16.0, 0, 0.0), 90.0 + sx * 10.0)
		_prop("pallet_boxes", Vector3(sx * 15.0, 0, -10.0), 20.0)
		_prop("pallet_boxes", Vector3(sx * 15.0, 0, 10.0), -20.0)
		_prop("crate", Vector3(sx * 5.0, 0, -4.5), 10.0, 0.85)
		_prop("crate", Vector3(sx * 5.0, 0, 4.5), -15.0, 0.85)
		_prop("barrel", Vector3(sx * 16.8, 0, -3.5))
		_prop("barrel", Vector3(sx * 16.8, 0, 3.5))
		_prop("barrel", Vector3(sx * 17.8, 0, 4.4))
		_prop("barrier", Vector3(sx * 20.6, 0, -11.5), 90.0)
		_prop("barrier", Vector3(sx * 20.6, 0, 11.5), 90.0)
		for z in [-12.0, 12.0]:
			_prop("pillar_steel", Vector3(sx * 19.0, 0, z))
	# lampes suspendues et leurs lumières
	for pos in [Vector3(-14, 4.4, 0), Vector3(14, 4.4, 0), Vector3(0, 4.4, -10), Vector3(0, 4.4, 10), Vector3(-22, 4.4, 0), Vector3(22, 4.4, 0)]:
		_prop("ceiling_lamp", pos, 0.0)
		_light(pos + Vector3(0, -0.3, 0), Color(1.0, 0.78, 0.5), 2.2, 18.0)
	scene_root.set_meta("menu_spot", Vector3(-17.0, 0.0, -1.0))
	scene_root.set_meta("menu_yaw", PI / 2.0)
	_spawns(24.0)

func _build_ruins() -> void:
	_new_map("ruins", "Ruines", "Temple en ruine : plateforme centrale à rampes, colonnes, murs écroulés et grandes lignes de tir.", {
		"sky_top": Color(0.28, 0.45, 0.75), "sky_horizon": Color(0.85, 0.75, 0.60), "ground": Color(0.35, 0.28, 0.20),
		"ambient": Color(0.85, 0.78, 0.68), "ambient_energy": 0.55, "sun_energy": 1.15, "sun_rot": Vector3(-45, 35, 0)})
	var stone := _material("stone", Color(0.62, 0.52, 0.38), 0.25)
	_shell(Vector2(60, 60), 4.5, _material("sand", Color(0.60, 0.50, 0.34), 0.2), _material("stone", Color(0.56, 0.46, 0.34), 0.25))
	# plateforme centrale, rampes et parapets
	_block("Platform", Vector3(0, 1.0, 0), Vector3(12, 2, 12), stone)
	_ramp("RampWest", Vector3(-12, 0, 0), Vector3(-6, 2, 0), 6.0, stone)
	_ramp("RampEast", Vector3(12, 0, 0), Vector3(6, 2, 0), 6.0, stone)
	_block("ParapetNorth", Vector3(0, 2.5, -5.7), Vector3(12, 1.0, 0.6), stone)
	_block("ParapetSouth", Vector3(0, 2.5, 5.7), Vector3(12, 1.0, 0.6), stone)
	_prop("crate", Vector3(3.0, 2.0, 3.0), 20.0)
	_prop("crate", Vector3(-3.0, 2.0, -3.0), -15.0)
	_prop("barrel", Vector3(-3.2, 2.0, 3.2))
	_prop("barrel", Vector3(3.2, 2.0, -3.2))
	_quad("column", 7.0, 7.0)
	# murs en ruine et murets
	_quad("ruin_wall", 12.0, 12.0, 90.0)
	_quad("ruin_wall", 12.0, 16.0, 90.0)
	_quad("ruin_wall", 6.0, 22.0, 0.0)
	_quad("ruin_wall", 10.0, 22.0, 0.0)
	_quad("ruin_low", 20.0, 10.0, 90.0)
	_quad("sandbags", 14.0, 4.0, 90.0)
	_quad("column_broken", 4.0, 17.0, 30.0)
	_quad("column", 22.0, 20.0)
	_quad("rock", 6.0, 12.0, 20.0, 0.0, 1.3)
	_quad("rock", 24.0, 16.0, 70.0, 0.0, 1.6)
	_quad("crate", 20.0, 3.5, 10.0)
	scene_root.set_meta("menu_spot", Vector3(-21.0, 0.0, 0.0))
	scene_root.set_meta("menu_yaw", PI / 2.0)
	_spawns(26.0)
