extends SceneTree
# Images de chaque carte : vue aérienne (maps/<id>/preview.png, utilisée par le menu) et vue depuis un point d'apparition.
#   tools/preview_maps.sh

const MapLoader = preload("res://scripts/map_loader.gd")
const AERIAL := {
	"arena": [Vector3(0, 36, 34), Vector3(0, 0, 0)],
	"warehouse": [Vector3(0, 32, 30), Vector3(0, 0, 0)],
	"ruins": [Vector3(0, 48, 46), Vector3(0, 0, 0)]
}
var started := false

func _process(_delta: float) -> bool:
	if not started:
		started = true
		run()
	return false

func run() -> void:
	var camera := Camera3D.new()
	camera.fov = 50.0
	root.add_child(camera)
	var out_dir := ProjectSettings.globalize_path("res://tools/previews")
	DirAccess.make_dir_recursive_absolute(out_dir)
	for info in MapLoader.list_maps():
		var map: Node3D = MapLoader.instantiate_map(info)
		if map == null:
			print("ILLISIBLE : ", info["id"])
			continue
		root.add_child(map)
		var spawns := MapLoader.spawns_of(map)
		print("carte ", info["id"], " : spawns équipe A=", spawns[0].size(), " B=", spawns[1].size(), "  props=", map.get_node("Props").get_child_count() if map.has_node("Props") else 0, "  collisions de props=", map.get_node("PropCollisions").get_child_count() if map.has_node("PropCollisions") else 0)
		# vue aérienne
		var view: Array = AERIAL.get(info["id"], [Vector3(0, 40, 36), Vector3.ZERO])
		camera.look_at_from_position(view[0], view[1], Vector3.UP)
		camera.fov = 50.0
		await create_timer(0.35).timeout
		var aerial: Image = root.get_texture().get_image()
		aerial.resize(640, 360, Image.INTERPOLATE_LANCZOS)
		var folder := ProjectSettings.globalize_path("res://maps/%s" % info["id"])
		if info["source"] == "project":
			aerial.save_png(folder + "/preview.png")
		aerial.save_png("%s/map_%s_aerienne.png" % [out_dir, info["id"]])
		# vue depuis un point d'apparition de l'équipe A, à hauteur d'yeux
		var spawn: Dictionary = MapLoader.spawn_for(spawns, 0, 2, 5)
		var eye: Vector3 = spawn["pos"] + Vector3(0, 1.6, 0)
		camera.fov = 85.0
		camera.look_at_from_position(eye, eye + Vector3(-sin(spawn["yaw"]), -0.04, -cos(spawn["yaw"])) * 10.0, Vector3.UP)
		await create_timer(0.35).timeout
		var ground_view: Image = root.get_texture().get_image()
		ground_view.save_png("%s/map_%s_spawn.png" % [out_dir, info["id"]])
		print("OK ", info["id"])
		root.remove_child(map)
		map.queue_free()
		await create_timer(0.1).timeout
	quit()
