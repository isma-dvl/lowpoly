extends RefCounted
# Thème visuel commun (menu, HUD, pause, paramètres) : couleurs, polices, boutons, champs, curseurs.

const FONT_BOLD := "res://assets/fonts/Rajdhani-Bold.ttf"
const FONT_SEMIBOLD := "res://assets/fonts/Rajdhani-SemiBold.ttf"
const FONT_MEDIUM := "res://assets/fonts/Rajdhani-Medium.ttf"

const ACCENT := Color(0.20, 0.86, 0.84)          # turquoise du jeu
const ACCENT_DARK := Color(0.07, 0.36, 0.38)
const BG := Color(0.035, 0.055, 0.085, 0.92)      # fond des panneaux
const BG_LIGHT := Color(0.075, 0.105, 0.145, 0.94)
const BORDER := Color(0.16, 0.24, 0.31)
const TEXT := Color(0.90, 0.95, 0.98)
const TEXT_DIM := Color(0.60, 0.69, 0.76)
const TEAM_COLORS := [Color(0.25, 0.55, 1.0), Color(1.0, 0.55, 0.15)]
const WARNING := Color(1.0, 0.72, 0.25)
const DANGER := Color(1.0, 0.32, 0.30)
const GOOD := Color(0.40, 0.95, 0.60)

static func font(path: String) -> Font:
	if ResourceLoader.exists(path):
		return load(path) as Font
	return null

static func bold() -> Font:
	return font(FONT_BOLD)

static func semibold() -> Font:
	return font(FONT_SEMIBOLD)

static func box(bg: Color, border: Color = Color(0, 0, 0, 0), border_width: int = 0, radius: int = 8, margin: float = 10.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin * 0.6
	style.content_margin_bottom = margin * 0.6
	return style

static func build() -> Theme:
	var theme := Theme.new()
	var regular := semibold()
	if regular != null:
		theme.default_font = regular
	theme.default_font_size = 18

	# --- Label
	theme.set_color("font_color", "Label", TEXT)
	theme.set_font_size("font_size", "Label", 18)

	# --- Panneaux
	theme.set_stylebox("panel", "PanelContainer", box(BG, BORDER, 2, 10, 18))
	theme.set_stylebox("panel", "Panel", box(BG, BORDER, 2, 10, 18))

	# --- Boutons
	var normal := box(BG_LIGHT, BORDER, 2, 7, 16)
	var hover := box(Color(0.10, 0.15, 0.20, 0.97), ACCENT, 2, 7, 16)
	var pressed := box(ACCENT_DARK, ACCENT, 2, 7, 16)
	var disabled := box(Color(0.06, 0.08, 0.10, 0.7), BORDER, 1, 7, 16)
	for state in [["normal", normal], ["hover", hover], ["pressed", pressed], ["disabled", disabled], ["focus", StyleBoxEmpty.new()]]:
		theme.set_stylebox(state[0], "Button", state[1])
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", Color.WHITE)
	theme.set_color("font_disabled_color", "Button", TEXT_DIM)
	theme.set_font_size("font_size", "Button", 22)
	if bold() != null:
		theme.set_font("font", "Button", bold())

	# bouton principal (rempli de turquoise)
	theme.set_type_variation("PrimaryButton", "Button")
	theme.set_stylebox("normal", "PrimaryButton", box(ACCENT, ACCENT, 2, 7, 18))
	theme.set_stylebox("hover", "PrimaryButton", box(ACCENT.lightened(0.18), Color.WHITE, 2, 7, 18))
	theme.set_stylebox("pressed", "PrimaryButton", box(ACCENT.darkened(0.2), ACCENT, 2, 7, 18))
	theme.set_color("font_color", "PrimaryButton", Color(0.02, 0.10, 0.12))
	theme.set_color("font_hover_color", "PrimaryButton", Color(0.0, 0.06, 0.08))
	theme.set_color("font_pressed_color", "PrimaryButton", Color(0.0, 0.06, 0.08))
	theme.set_font_size("font_size", "PrimaryButton", 24)

	# onglets de navigation du menu
	theme.set_type_variation("NavButton", "Button")
	theme.set_stylebox("normal", "NavButton", box(Color(0, 0, 0, 0.0), Color(0, 0, 0, 0), 0, 4, 14))
	theme.set_stylebox("hover", "NavButton", box(Color(1, 1, 1, 0.06), Color(0, 0, 0, 0), 0, 4, 14))
	theme.set_stylebox("pressed", "NavButton", box(Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.16), ACCENT, 0, 4, 14))
	theme.set_color("font_color", "NavButton", TEXT_DIM)
	theme.set_color("font_hover_color", "NavButton", Color.WHITE)
	theme.set_color("font_pressed_color", "NavButton", ACCENT)
	theme.set_font_size("font_size", "NavButton", 24)

	# bouton dangereux
	theme.set_type_variation("DangerButton", "Button")
	theme.set_stylebox("hover", "DangerButton", box(Color(0.25, 0.08, 0.08, 0.97), DANGER, 2, 7, 16))
	theme.set_stylebox("pressed", "DangerButton", box(Color(0.35, 0.10, 0.10, 0.97), DANGER, 2, 7, 16))

	# --- Champs de texte
	theme.set_stylebox("normal", "LineEdit", box(Color(0.02, 0.035, 0.055, 0.95), BORDER, 2, 6, 12))
	theme.set_stylebox("focus", "LineEdit", box(Color(0.02, 0.045, 0.07, 0.98), ACCENT, 2, 6, 12))
	theme.set_stylebox("read_only", "LineEdit", box(Color(0.03, 0.04, 0.05, 0.8), BORDER, 2, 6, 12))
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_color("font_placeholder_color", "LineEdit", Color(TEXT_DIM, 0.6))
	theme.set_color("caret_color", "LineEdit", ACCENT)
	theme.set_color("selection_color", "LineEdit", Color(ACCENT, 0.35))
	theme.set_font_size("font_size", "LineEdit", 20)

	# --- Listes déroulantes
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		theme.set_stylebox(state, "OptionButton", theme.get_stylebox(state, "Button"))
	theme.set_color("font_color", "OptionButton", TEXT)
	theme.set_color("font_hover_color", "OptionButton", Color.WHITE)
	theme.set_color("font_pressed_color", "OptionButton", Color.WHITE)
	theme.set_font_size("font_size", "OptionButton", 20)
	theme.set_stylebox("panel", "PopupMenu", box(Color(0.04, 0.06, 0.09, 0.98), ACCENT, 2, 8, 6))
	theme.set_stylebox("hover", "PopupMenu", box(Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.22), Color(0, 0, 0, 0), 0, 5, 6))
	theme.set_color("font_color", "PopupMenu", TEXT)
	theme.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	theme.set_font_size("font_size", "PopupMenu", 20)
	theme.set_constant("v_separation", "PopupMenu", 8)

	# --- Cases à cocher
	theme.set_color("font_color", "CheckButton", TEXT)
	theme.set_color("font_hover_color", "CheckButton", Color.WHITE)
	theme.set_color("font_pressed_color", "CheckButton", ACCENT)
	theme.set_font_size("font_size", "CheckButton", 20)
	for state in ["normal", "hover", "pressed", "focus"]:
		theme.set_stylebox(state, "CheckButton", StyleBoxEmpty.new())

	# --- Curseurs
	theme.set_stylebox("slider", "HSlider", box(Color(0.02, 0.035, 0.055, 0.95), BORDER, 1, 4, 0))
	theme.set_stylebox("grabber_area", "HSlider", box(ACCENT_DARK, Color(0, 0, 0, 0), 0, 4, 0))
	theme.set_stylebox("grabber_area_highlight", "HSlider", box(ACCENT, Color(0, 0, 0, 0), 0, 4, 0))
	theme.get_stylebox("slider", "HSlider").content_margin_top = 4
	theme.get_stylebox("slider", "HSlider").content_margin_bottom = 4

	# --- Barres de progression
	theme.set_stylebox("background", "ProgressBar", box(Color(0, 0, 0, 0.5), Color(1, 1, 1, 0.12), 1, 3, 0))
	theme.set_stylebox("fill", "ProgressBar", box(ACCENT, Color(0, 0, 0, 0), 0, 3, 0))
	return theme
