extends Control
# Masque de lunette (fusil de précision) : tout est noir sauf un disque central.

func _ready() -> void:
	resized.connect(queue_redraw)

func _draw() -> void:
	var size := get_viewport_rect().size
	var center := size / 2.0
	var radius := size.y * 0.42
	var ring_width := size.length() - radius
	draw_arc(center, radius + ring_width / 2.0, 0.0, TAU, 128, Color.BLACK, ring_width, true)
	draw_line(center + Vector2(-radius, 0), center + Vector2(radius, 0), Color(0, 0, 0, 0.8), 1.5)
	draw_line(center + Vector2(0, -radius), center + Vector2(0, radius), Color(0, 0, 0, 0.8), 1.5)
	draw_circle(center, 2.5, Color(0.9, 0.1, 0.1, 0.9))
