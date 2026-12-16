extends RefCounted
# Chargement des modèles 3D (.glb) : ceux du projet (res://assets) et ceux ajoutés par
# le joueur dans le dossier user://mods (même organisation de sous-dossiers).
# Un fichier présent dans user://mods REMPLACE celui du projet : c'est le moyen
# d'ajouter ou de modifier des modèles sans toucher au jeu.

const ASSET_DIR := "res://assets/"
const MOD_DIR := "user://mods/"

# Instancie un modèle. `relative_path` : par exemple "weapons/assault_rifle.glb".
# Renvoie null si le fichier est introuvable (le jeu peut alors utiliser sa version de secours).
static func load_model(relative_path: String) -> Node3D:
	var mod_path := MOD_DIR + relative_path
	if FileAccess.file_exists(mod_path):
		var from_mod := _load_runtime(mod_path)
		if from_mod != null:
			return from_mod
	var project_path := ASSET_DIR + relative_path
	if ResourceLoader.exists(project_path):
		var scene = load(project_path)
		if scene is PackedScene:
			return scene.instantiate() as Node3D
	return null

# Liste les modèles d'une catégorie (ex. "hats") : noms de fichiers sans extension,
# projet + dossier de mods, sans doublon.
static func list_models(category: String) -> Array:
	var names: Array = []
	for base in [ASSET_DIR, MOD_DIR]:
		var dir := DirAccess.open(base + category)
		if dir == null:
			continue
		for file in dir.get_files():
			# Dans un jeu exporté, les fichiers importés s'appellent "xxx.glb.import" ou "xxx.glb.remap".
			var clean := file.trim_suffix(".import").trim_suffix(".remap")
			if clean.ends_with(".glb"):
				var model_name := clean.get_basename()
				if not names.has(model_name):
					names.append(model_name)
	names.sort()
	return names

# Point d'accroche (noeud vide nommé "Muzzle", "LeftHand"...) ou null.
static func find_marker(root: Node, marker_name: String) -> Node3D:
	return root.find_child(marker_name, true, false) as Node3D

# Recolore tous les matériaux portant ce nom (ex. "accent") sans modifier le fichier d'origine.
static func recolor(root: Node, material_name: String, color: Color) -> void:
	for mesh_instance in meshes_of(root):
		for i in range(mesh_instance.get_surface_override_material_count()):
			var material: Material = mesh_instance.get_active_material(i)
			if material is StandardMaterial3D and material.resource_name == material_name:
				var copy: StandardMaterial3D = material.duplicate()
				copy.albedo_color = color
				if copy.emission_enabled:
					copy.emission = color.darkened(0.6)
				mesh_instance.set_surface_override_material(i, copy)

static func meshes_of(root: Node) -> Array:
	var result: Array = []
	if root is MeshInstance3D:
		result.append(root)
	for child in root.get_children():
		result.append_array(meshes_of(child))
	return result

# Désactive les ombres projetées par un modèle (arme tenue en main, par exemple).
static func disable_shadows(root: Node) -> void:
	for mesh_instance in meshes_of(root):
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Boîte englobante (dans le repère de `root`) de tous les maillages d'un modèle.
static func bounds_of(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	var inverse := root.global_transform.affine_inverse()
	for mesh_instance in meshes_of(root):
		var box: AABB = (inverse * mesh_instance.global_transform) * mesh_instance.get_aabb()
		result = box if first else result.merge(box)
		first = false
	return result

# Charge un fichier .glb quelconque (même hors du projet) sans passer par l'import.
static func load_glb_file(file_path: String) -> Node3D:
	return _load_runtime(file_path)

static func _load_runtime(file_path: String) -> Node3D:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(file_path, state) != OK:
		push_warning("Modèle illisible : %s" % file_path)
		return null
	return document.generate_scene(state) as Node3D
