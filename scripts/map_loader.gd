extends RefCounted
# Cartes du jeu : détection automatique, chargement, collisions des props et points d'apparition.
#
#  - Cartes du projet : res://maps/<id>/map.tscn  (scène Godot, éditable dans l'éditeur)
#  - Cartes ajoutées  : user://mods/maps/<id>/map.glb  (+ map.json facultatif : nom, description, ciel...)
# Voir maps/README.md pour les conventions (points "Spawn_A_1".."Spawn_B_5", marqueurs de collision des props...).

const AssetsLib = preload("res://scripts/assets.gd")
const PROJECT_DIR := "res://maps/"
const MOD_DIR := "user://mods/maps/"

# ------------------------------------------------------------------ liste

# Renvoie [{id, name, description, source ("project"/"mod"), path, preview}] ; un mod de même id remplace la carte du projet.
static func list_maps() -> Array:
	var result: Array = []
	var seen := {}
	for map_id in _directories(MOD_DIR):
		var info := _mod_info(map_id)
		if not info.is_empty():
			result.append(info)
			seen[map_id] = true
	for map_id in _directories(PROJECT_DIR):
		if seen.has(map_id):
			continue
		var info := _project_info(map_id)
		if not info.is_empty():
			result.append(info)
	result.sort_custom(func(a, b): return String(a["name"]) < String(b["name"]))
	return result

static func find(map_id: String) -> Dictionary:
	for info in list_maps():
		if info["id"] == map_id:
			return info
	return {}

static func load_preview(info: Dictionary) -> Texture2D:
	var path: String = info.get("preview", "")
	if path == "":
		return null
	if path.begins_with("res://"):
		return load(path) as Texture2D if ResourceLoader.exists(path) else null
	if FileAccess.file_exists(path):
		var image := Image.load_from_file(path)
		return ImageTexture.create_from_image(image) if image != null else null
	return null

static func _directories(base: String) -> PackedStringArray:
	var dir := DirAccess.open(base)
	if dir == null:
		return PackedStringArray()
	var names := dir.get_directories()
	names.sort()
	return names

static func _project_info(map_id: String) -> Dictionary:
	var path := PROJECT_DIR + map_id + "/map.tscn"
	if not ResourceLoader.exists(path):
		return {}
	var scene := load(path) as PackedScene
	if scene == null:
		return {}
	return {
		"id": map_id, "name": _scene_meta(scene, "map_name", map_id.capitalize()),
		"description": _scene_meta(scene, "map_description", ""), "source": "project", "path": path,
		"preview": PROJECT_DIR + map_id + "/preview.png"
	}

static func _mod_info(map_id: String) -> Dictionary:
	var folder := MOD_DIR + map_id + "/"
	if not FileAccess.file_exists(folder + "map.glb"):
		return {}
	var config := _read_json(folder + "map.json")
	return {
		"id": map_id, "name": String(config.get("name", map_id.capitalize())),
		"description": String(config.get("description", "Carte ajoutée (dossier mods).")), "source": "mod",
		"path": folder + "map.glb", "preview": folder + "preview.png", "config": config
	}

static func _scene_meta(scene: PackedScene, key: String, fallback: String) -> String:
	var state := scene.get_state()
	for i in range(state.get_node_property_count(0)):
		if state.get_node_property_name(0, i) == "metadata/" + key:
			return String(state.get_node_property_value(0, i))
	return fallback

static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}

# ------------------------------------------------------------------ chargement

# Instancie une carte prête à jouer (collisions des props créées). Renvoie null si introuvable.
static func instantiate_map(info: Dictionary) -> Node3D:
	if info.is_empty():
		return null
	var root: Node3D
	if info["source"] == "project":
		var scene := load(info["path"]) as PackedScene
		if scene == null:
			return null
		root = scene.instantiate() as Node3D
		var props := root.get_node_or_null("Props")
		if props != null:
			_build_prop_collisions(root, props)
	else:
		root = _load_mod_map(info)
	return root

static func _load_mod_map(info: Dictionary) -> Node3D:
	var model := AssetsLib.load_glb_file(info["path"])
	if model == null:
		return null
	var root := Node3D.new()
	root.name = "ModMap"
	root.add_child(model)
	# Tout objet porte sa collision (maillage exact), sauf ceux dont le nom commence par "NoCol".
	for mesh_instance in AssetsLib.meshes_of(model):
		if not String(mesh_instance.name).begins_with("NoCol"):
			mesh_instance.create_trimesh_collision()
	_add_environment(root, info.get("config", {}))
	return root

static func _color(config: Dictionary, key: String, fallback: Color) -> Color:
	var value = config.get(key)
	if value is Array and value.size() >= 3:
		return Color(float(value[0]), float(value[1]), float(value[2]))
	return fallback

static func _add_environment(root: Node3D, config: Dictionary) -> void:
	var world_env := WorldEnvironment.new()
	world_env.name = "Environment"
	var environment := Environment.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = _color(config, "sky_top", Color(0.10, 0.22, 0.42))
	sky_material.sky_horizon_color = _color(config, "sky_horizon", Color(0.55, 0.68, 0.80))
	sky_material.ground_horizon_color = sky_material.sky_horizon_color
	sky_material.ground_bottom_color = _color(config, "ground", Color(0.10, 0.12, 0.15))
	var sky := Sky.new()
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = _color(config, "ambient", Color(0.62, 0.72, 0.85))
	environment.ambient_light_energy = float(config.get("ambient_energy", 0.65))
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = environment
	root.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = float(config.get("sun_energy", 1.3))
	sun.shadow_enabled = true
	root.add_child(sun)

# ------------------------------------------------------------------ collisions des props

# Transformation d'un noeud exprimée dans le repère de la carte (la scène n'est pas encore dans l'arbre).
static func xform_in(root: Node, node: Node3D) -> Transform3D:
	var result := node.transform
	var parent := node.get_parent()
	while parent != null and parent != root and parent is Node3D:
		result = (parent as Node3D).transform * result
		parent = parent.get_parent()
	return result

# Chaque prop peut contenir des marqueurs : "ColBox*" (dimensions = échelle du noeud), "ColCyl*" (échelle x = diamètre,
# y = hauteur) ou "ColNone" (aucune collision). Sans marqueur, une boîte englobante est utilisée.
static func _build_prop_collisions(root: Node3D, props: Node) -> void:
	var holder := Node3D.new()
	holder.name = "PropCollisions"
	root.add_child(holder)
	for prop in props.get_children():
		if not (prop is Node3D):
			continue
		var boxes: Array = []
		var cylinders: Array = []
		var disabled := [false]
		_collect_markers(prop, boxes, cylinders, disabled)
		if disabled[0]:
			continue
		for marker in boxes:
			var t := xform_in(root, marker)
			_add_body(holder, Transform3D(t.basis.orthonormalized(), t.origin), _box_shape(t.basis.get_scale().abs()))
		for marker in cylinders:
			var t := xform_in(root, marker)
			var scale := t.basis.get_scale().abs()
			var cylinder := CylinderShape3D.new()
			cylinder.radius = scale.x * 0.5
			cylinder.height = scale.y
			_add_body(holder, Transform3D(Basis.IDENTITY, t.origin), cylinder)
		if boxes.is_empty() and cylinders.is_empty():
			var bounds := _bounds(root, prop)
			if bounds.size.length() > 0.01:
				_add_body(holder, Transform3D(Basis.IDENTITY, bounds.get_center()), _box_shape(bounds.size))

static func _collect_markers(node: Node, boxes: Array, cylinders: Array, disabled: Array) -> void:
	for child in node.get_children():
		var child_name := String(child.name)
		if child_name.begins_with("ColBox"):
			boxes.append(child)
		elif child_name.begins_with("ColCyl"):
			cylinders.append(child)
		elif child_name.begins_with("ColNone"):
			disabled[0] = true
		_collect_markers(child, boxes, cylinders, disabled)

static func _box_shape(size: Vector3) -> BoxShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	return shape

static func _add_body(parent: Node3D, transform: Transform3D, shape: Shape3D) -> void:
	var body := StaticBody3D.new()
	body.name = "PropBody"
	body.transform = transform
	var shape_node := CollisionShape3D.new()
	shape_node.shape = shape
	body.add_child(shape_node)
	parent.add_child(body)

static func _bounds(root: Node3D, prop: Node3D) -> AABB:
	var result := AABB()
	var first := true
	for mesh_instance in AssetsLib.meshes_of(prop):
		var box: AABB = xform_in(root, mesh_instance) * mesh_instance.get_aabb()
		result = box if first else result.merge(box)
		first = false
	return result

# ------------------------------------------------------------------ points d'apparition

# {0: [Transform3D...], 1: [...]} d'après les noeuds "Spawn_A_n" (équipe 0) et "Spawn_B_n" (équipe 1).
static func spawns_of(root: Node3D) -> Dictionary:
	var found := {0: [], 1: []}
	for node in root.find_children("Spawn_*", "Node3D", true, false):
		var parts := String(node.name).split("_")
		if parts.size() < 3:
			continue
		var team := 0 if parts[1] == "A" else 1
		found[team].append([int(parts[2]), xform_in(root, node)])
	var result := {0: [], 1: []}
	for team in [0, 1]:
		found[team].sort_custom(func(a, b): return a[0] < b[0])
		for entry in found[team]:
			result[team].append(entry[1])
	return result

# Position et orientation (yaw) du point d'apparition numéro `index` de l'équipe.
static func spawn_for(spawns: Dictionary, team: int, index: int, count: int) -> Dictionary:
	var list: Array = spawns.get(team, [])
	if list.is_empty():
		var z := (float(index) - (count - 1) / 2.0) * 4.0
		return {"pos": Vector3(-8.0 if team == 0 else 8.0, 0.15, z), "yaw": -PI / 2.0 if team == 0 else PI / 2.0}
	var xf: Transform3D = list[index % list.size()]
	return {"pos": xf.origin, "yaw": xf.basis.get_euler().y}
