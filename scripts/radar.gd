extends Control
# Radar circulaire : coéquipiers vus du dessus, l'avant du joueur est en haut.

const RADIUS := 72.0
var dots: Array = []   # [{ "offset": Vector2 (pixels), "color": Color }]

func _ready() -> void:
	custom_minimum_size = Vector2(RADIUS * 2.0 + 4.0, RADIUS * 2.0 + 4.0)

func set_dots(new_dots: Array) -> void:
	dots = new_dots
	queue_redraw()

func _draw() -> void:
	var center := Vector2(RADIUS + 2.0, RADIUS + 2.0)
	draw_circle(center, RADIUS, Color(0.02, 0.04, 0.06, 0.55))
	draw_arc(center, RADIUS, 0.0, TAU, 64, Color(0.20, 0.86, 0.84, 0.85), 2.0, true)
	draw_arc(center, RADIUS * 0.5, 0.0, TAU, 48, Color(1, 1, 1, 0.12), 1.0, true)
	draw_line(center + Vector2(-RADIUS, 0), center + Vector2(RADIUS, 0), Color(1, 1, 1, 0.10), 1.0)
	draw_line(center + Vector2(0, -RADIUS), center + Vector2(0, RADIUS), Color(1, 1, 1, 0.10), 1.0)
	for dot in dots:
		var p: Vector2 = center + dot["offset"]
		draw_circle(p, 5.5, Color(0, 0, 0, 0.7))
		draw_circle(p, 4.0, dot["color"])
	# le joueur : petite flèche vers le haut
	var arrow := PackedVector2Array([center + Vector2(0, -8), center + Vector2(6, 6), center + Vector2(0, 3), center + Vector2(-6, 6)])
	draw_colored_polygon(arrow, Color.WHITE)
