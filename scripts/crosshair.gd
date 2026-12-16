extends Control
# Viseur dynamique : les branches s'écartent quand on bouge, saute ou tire. Marqueur de touche en croix.

var spread := 0.0
var shown_spread := 0.0
var hit_time := 0.0
var hit_color := Color(1.0, 0.3, 0.3)

func show_hit(head: bool) -> void:
	hit_time = 1.0
	hit_color = Color(1.0, 0.85, 0.15) if head else Color(1.0, 0.35, 0.3)

func _process(delta: float) -> void:
	shown_spread = lerpf(shown_spread, spread, minf(1.0, delta * 14.0))
	hit_time = maxf(0.0, hit_time - delta * 4.5)
	queue_redraw()

func _draw() -> void:
	var gap := 5.0 + shown_spread
	var length := 9.0
	var shadow := Color(0, 0, 0, 0.55)
	var color := Color(1, 1, 1, 0.95)
	for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(direction * (gap - 1.0), direction * (gap + length + 1.0), shadow, 5.0)
	for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(direction * gap, direction * (gap + length), color, 2.5)
	draw_circle(Vector2.ZERO, 2.0, shadow)
	draw_circle(Vector2.ZERO, 1.2, color)
	if hit_time > 0.0:
		var c := Color(hit_color, hit_time)
		var inner := 7.0 + (1.0 - hit_time) * 4.0
		var outer := inner + 9.0
		for diagonal in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			var d: Vector2 = diagonal.normalized()
			draw_line(d * inner, d * outer, Color(0, 0, 0, 0.6 * hit_time), 5.0)
			draw_line(d * inner, d * outer, c, 3.0)
