extends Control
# Arcs rouges autour du viseur : indiquent d'où viennent les dégâts (0 = devant, positif = à droite).

var hits: Array = []   # [{ "angle": float, "life": float }]

func add_hit(angle: float) -> void:
	hits.append({"angle": angle, "life": 1.0})

func _process(delta: float) -> void:
	if hits.is_empty():
		return
	for hit in hits:
		hit["life"] = float(hit["life"]) - delta * 1.1
	hits = hits.filter(func(h): return float(h["life"]) > 0.0)
	queue_redraw()

func _draw() -> void:
	for hit in hits:
		var life: float = hit["life"]
		var a: float = float(hit["angle"]) - PI / 2.0
		draw_arc(Vector2.ZERO, 130.0, a - 0.32, a + 0.32, 14, Color(0, 0, 0, 0.45 * life), 14.0, true)
		draw_arc(Vector2.ZERO, 130.0, a - 0.30, a + 0.30, 14, Color(1.0, 0.25, 0.22, 0.95 * life), 9.0, true)
