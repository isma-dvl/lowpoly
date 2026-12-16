extends RefCounted
# Interface en jeu : santé, munitions, score, radar, viseur dynamique, fil d'éliminations, messages.
# main.gd lui envoie les informations ; ici on ne fait que dessiner.

const UiTheme = preload("res://scripts/ui_theme.gd")
const CrosshairScript = preload("res://scripts/crosshair.gd")
const RadarScript = preload("res://scripts/radar.gd")
const ArrowsScript = preload("res://scripts/damage_arrows.gd")
const ScopeOverlay = preload("res://scripts/scope_overlay.gd")

var layer: CanvasLayer
var root: Control
# santé
var health_value: Label
var health_fill: ColorRect
var health_max := 100
# munitions
var weapon_name: Label
var ammo_current: Label
var ammo_reserve: Label
var reload_bar: ProgressBar
var reload_hint: Label
var level_label: Label
# haut de l'écran
var score_a_name: Label
var score_a: Label
var score_b_name: Label
var score_b: Label
var timer_label: Label
var subtitle_label: Label
# centre
var center_label: Label
var dead_label: Label
var crosshair: Control
var arrows: Control
var scope_overlay: Control
var vignette: TextureRect
# divers
var radar: Control
var feed_box: VBoxContainer
var info_label: Label
var fps_label: Label
var scoreboard_panel: PanelContainer
var scoreboard_content: HBoxContainer
var center_text := ""
var center_color := Color.WHITE
var low_ammo := false
var ammo_now := 30
var ammo_reserve_now := 120
var reloading := false

func build(parent: Node, theme: Theme) -> void:
	layer = CanvasLayer.new()
	parent.add_child(layer)
	root = Control.new()
	root.theme = theme
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	_build_vignette()
	_build_center()
	_build_health()
	_build_ammo()
	_build_top()
	_build_corners()
	_build_scoreboard()

	scope_overlay = ScopeOverlay.new()
	scope_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scope_overlay.visible = false
	root.add_child(scope_overlay)
	_ignore_mouse(root)
	layer.visible = false

func _ignore_mouse(node: Node) -> void:
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)

func _label(text: String, size: int, color: Color, bold: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if bold and UiTheme.bold() != null:
		label.add_theme_font_override("font", UiTheme.bold())
	return label

func _outlined(label: Label) -> Label:
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	return label

# ------------------------------------------------------------------ construction

func _build_vignette() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.45, 1.0])
	gradient.colors = PackedColorArray([Color(0.9, 0.05, 0.05, 0.0), Color(0.9, 0.05, 0.05, 0.85)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 256
	texture.height = 256
	vignette = TextureRect.new()
	vignette.texture = texture
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.modulate.a = 0.0
	root.add_child(vignette)

func _build_center() -> void:
	# ancre au centre de l'écran : viseur, flèches de dégâts
	var anchor := Control.new()
	anchor.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	root.add_child(anchor)
	arrows = ArrowsScript.new()
	anchor.add_child(arrows)
	crosshair = CrosshairScript.new()
	anchor.add_child(crosshair)

	# messages centrés : libellés sur toute la largeur de l'écran (centrage par alignement du texte)
	center_label = _outlined(_label("", 54, Color.WHITE, true))
	center_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	center_label.offset_top = 150.0
	center_label.offset_bottom = 230.0
	center_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(center_label)

	dead_label = _outlined(_label("", 30, UiTheme.DANGER, true))
	dead_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	dead_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dead_label.offset_top = -250.0
	dead_label.offset_bottom = -200.0
	dead_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dead_label.visible = false
	root.add_child(dead_label)

func _bottom_corner(left: bool) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT if left else Control.PRESET_BOTTOM_RIGHT)
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.grow_horizontal = Control.GROW_DIRECTION_END if left else Control.GROW_DIRECTION_BEGIN
	if left:
		box.offset_left = 30.0
	else:
		box.offset_right = -30.0
	box.offset_bottom = -26.0
	box.offset_top = -26.0
	box.add_theme_constant_override("separation", 2)
	root.add_child(box)
	return box

func _build_health() -> void:
	var box := _bottom_corner(true)
	var caption := _outlined(_label("SANTÉ", 16, UiTheme.TEXT_DIM, true))
	box.add_child(caption)
	health_value = _outlined(_label("100", 66, Color.WHITE, true))
	box.add_child(health_value)
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(250, 10)
	var back := ColorRect.new()
	back.color = Color(0, 0, 0, 0.55)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar.add_child(back)
	health_fill = ColorRect.new()
	health_fill.color = UiTheme.GOOD
	health_fill.size = Vector2(250, 10)
	bar.add_child(health_fill)
	box.add_child(bar)

func _build_ammo() -> void:
	var box := _bottom_corner(false)
	level_label = _outlined(_label("", 18, UiTheme.WARNING, true))
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(level_label)
	weapon_name = _outlined(_label("", 20, UiTheme.ACCENT, true))
	weapon_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(weapon_name)
	var numbers := HBoxContainer.new()
	numbers.alignment = BoxContainer.ALIGNMENT_END
	numbers.add_theme_constant_override("separation", 10)
	ammo_current = _outlined(_label("30", 66, Color.WHITE, true))
	numbers.add_child(ammo_current)
	var reserve_box := VBoxContainer.new()
	reserve_box.alignment = BoxContainer.ALIGNMENT_END
	ammo_reserve = _outlined(_label("/ 120", 28, UiTheme.TEXT_DIM, true))
	reserve_box.add_child(ammo_reserve)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 10)
	reserve_box.add_child(spacer)
	numbers.add_child(reserve_box)
	box.add_child(numbers)
	reload_hint = _outlined(_label("", 20, UiTheme.WARNING, true))
	reload_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(reload_hint)
	reload_bar = ProgressBar.new()
	reload_bar.custom_minimum_size = Vector2(250, 8)
	reload_bar.show_percentage = false
	reload_bar.max_value = 1.0
	reload_bar.visible = false
	box.add_child(reload_bar)

func _score_panel(team: int) -> Array:
	var color: Color = UiTheme.TEAM_COLORS[team]
	var panel := PanelContainer.new()
	var style := UiTheme.box(Color(color.r * 0.28, color.g * 0.28, color.b * 0.28, 0.88), color, 0, 6, 14)
	style.border_width_bottom = 4
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(170, 0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var team_label := _label("", 18, color.lightened(0.3), true)
	team_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var score := _label("0", 40, Color.WHITE, true)
	if team == 0:
		row.add_child(team_label)
		row.add_child(score)
		team_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	else:
		row.add_child(score)
		row.add_child(team_label)
		team_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	panel.add_child(row)
	return [panel, team_label, score]

func _build_top() -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.offset_top = 16.0
	bar.add_theme_constant_override("separation", 4)
	root.add_child(bar)
	var a := _score_panel(0)
	score_a_name = a[1]
	score_a = a[2]
	bar.add_child(a[0])
	var timer_panel := PanelContainer.new()
	timer_panel.add_theme_stylebox_override("panel", UiTheme.box(Color(0.02, 0.035, 0.055, 0.92), UiTheme.BORDER, 1, 6, 12))
	timer_panel.custom_minimum_size = Vector2(190, 0)
	var timer_box := VBoxContainer.new()
	timer_box.add_theme_constant_override("separation", -6)
	timer_label = _label("", 36, Color.WHITE, true)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_box.add_child(timer_label)
	subtitle_label = _label("", 14, UiTheme.TEXT_DIM, true)
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_box.add_child(subtitle_label)
	timer_panel.add_child(timer_box)
	bar.add_child(timer_panel)
	var b := _score_panel(1)
	score_b_name = b[1]
	score_b = b[2]
	bar.add_child(b[0])

func _build_corners() -> void:
	# haut gauche : radar puis informations
	var left := VBoxContainer.new()
	left.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	left.offset_left = 24.0
	left.offset_top = 20.0
	left.add_theme_constant_override("separation", 6)
	root.add_child(left)
	radar = RadarScript.new()
	left.add_child(radar)
	info_label = _outlined(_label("", 15, UiTheme.TEXT))
	left.add_child(info_label)
	fps_label = _outlined(_label("", 14, UiTheme.GOOD))
	fps_label.visible = false
	left.add_child(fps_label)
	# haut droite : fil d'éliminations
	feed_box = VBoxContainer.new()
	feed_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	feed_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	feed_box.offset_left = -24.0
	feed_box.offset_right = -24.0
	feed_box.offset_top = 20.0
	feed_box.add_theme_constant_override("separation", 5)
	root.add_child(feed_box)

func _build_scoreboard() -> void:
	scoreboard_panel = PanelContainer.new()
	scoreboard_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	scoreboard_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	scoreboard_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	scoreboard_panel.add_theme_stylebox_override("panel", UiTheme.box(Color(0.02, 0.035, 0.055, 0.93), UiTheme.ACCENT, 2, 12, 22))
	scoreboard_content = HBoxContainer.new()
	scoreboard_content.add_theme_constant_override("separation", 40)
	scoreboard_panel.add_child(scoreboard_content)
	scoreboard_panel.visible = false
	root.add_child(scoreboard_panel)

# ------------------------------------------------------------------ mises à jour

func set_visible(value: bool) -> void:
	layer.visible = value

func set_health(value: int, max_value: int = 100) -> void:
	health_max = max_value
	var ratio := clampf(float(value) / float(max_value), 0.0, 1.0)
	health_value.text = str(maxi(value, 0))
	var color := UiTheme.GOOD if ratio > 0.6 else (UiTheme.WARNING if ratio > 0.3 else UiTheme.DANGER)
	health_fill.color = color
	health_fill.size.x = 250.0 * ratio
	health_value.add_theme_color_override("font_color", Color.WHITE if ratio > 0.3 else UiTheme.DANGER)

func set_ammo(current: int, reserve: int, magazine: int) -> void:
	ammo_now = current
	ammo_reserve_now = reserve
	ammo_current.text = str(current)
	ammo_reserve.text = "/ %d" % reserve
	low_ammo = magazine > 0 and current <= maxi(1, int(ceil(magazine * 0.25)))
	ammo_current.add_theme_color_override("font_color", UiTheme.WARNING if current > 0 and low_ammo else (UiTheme.DANGER if current == 0 else Color.WHITE))
	_update_ammo_hint()

func set_reload(active: bool, fraction: float) -> void:
	reloading = active
	reload_bar.visible = active
	if active:
		reload_bar.value = clampf(fraction, 0.0, 1.0)
	_update_ammo_hint()

func _update_ammo_hint() -> void:
	if reloading:
		reload_hint.text = "RECHARGEMENT"
	elif low_ammo:
		reload_hint.text = "RECHARGER  [R]" if ammo_reserve_now > 0 else "PLUS DE MUNITIONS"
	else:
		reload_hint.text = ""

func set_weapon(weapon_label: String) -> void:
	weapon_name.text = weapon_label.to_upper()

func set_level(text: String) -> void:
	level_label.text = text

func set_scores(a_name: String, a_score: int, b_name: String, b_score: int) -> void:
	score_a_name.text = a_name
	score_a.text = str(a_score)
	score_b_name.text = b_name
	score_b.text = str(b_score)

func set_timer(text: String, subtitle: String) -> void:
	timer_label.text = text
	subtitle_label.text = subtitle

func set_center(text: String, color: Color) -> void:
	if text == center_text and color == center_color:
		return
	var text_changed := text != center_text
	center_text = text
	center_color = color
	center_label.text = text
	center_label.add_theme_color_override("font_color", color)
	if text_changed and text != "":
		center_label.pivot_offset = Vector2(root.size.x * 0.5, 40.0)
		center_label.scale = Vector2(1.35, 1.35)
		center_label.modulate.a = 0.0
		var tween := center_label.create_tween().set_parallel(true)
		tween.tween_property(center_label, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(center_label, "modulate:a", 1.0, 0.15)

func set_dead(is_dead: bool, text: String) -> void:
	dead_label.visible = is_dead
	dead_label.text = text

func hit_marker(head: bool) -> void:
	crosshair.show_hit(head)

func flash_damage() -> void:
	vignette.modulate.a = 1.0
	root.create_tween().tween_property(vignette, "modulate:a", 0.0, 0.55)

func add_damage_direction(angle: float) -> void:
	arrows.add_hit(angle)

func set_crosshair_spread(pixels: float) -> void:
	crosshair.spread = pixels

func set_scope(active: bool) -> void:
	scope_overlay.visible = active
	crosshair.visible = not active
	arrows.visible = not active

func set_info(text: String) -> void:
	info_label.text = text

func set_fps(text: String, show: bool) -> void:
	fps_label.visible = show
	fps_label.text = text

# `dots` : [{ "offset": Vector2 en pixels, "color": Color }]
func set_radar(dots: Array) -> void:
	radar.set_dots(dots)

func add_kill(killer: String, killer_color: Color, weapon: String, victim: String, victim_color: Color, headshot: bool) -> void:
	var row := PanelContainer.new()
	var style := UiTheme.box(Color(0.02, 0.035, 0.055, 0.78), killer_color, 0, 5, 10)
	style.border_width_left = 4
	row.add_theme_stylebox_override("panel", style)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 9)
	line.add_child(_label(killer, 19, killer_color.lightened(0.25), true))
	line.add_child(_label(weapon.to_upper(), 13, UiTheme.TEXT_DIM, true))
	if headshot:
		var tag := PanelContainer.new()
		tag.add_theme_stylebox_override("panel", UiTheme.box(Color(1.0, 0.8, 0.15), Color(0, 0, 0, 0), 0, 3, 5))
		tag.add_child(_label("TÊTE", 12, Color(0.1, 0.08, 0.0), true))
		line.add_child(tag)
	line.add_child(_label("»", 19, UiTheme.TEXT_DIM, true))
	line.add_child(_label(victim, 19, victim_color.lightened(0.25), true))
	row.add_child(line)
	feed_box.add_child(row)
	_ignore_mouse(row)
	while feed_box.get_child_count() > 5:
		var oldest := feed_box.get_child(0)
		feed_box.remove_child(oldest)
		oldest.queue_free()
	var tween := row.create_tween()
	tween.tween_interval(5.0)
	tween.tween_property(row, "modulate:a", 0.0, 0.6)
	tween.tween_callback(row.queue_free)
