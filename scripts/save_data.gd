extends RefCounted
# Sauvegarde locale : paramètres, profil (pseudo, personnalisation) et statistiques.

const PATH := "user://lowpoly_fps.cfg"

const DEFAULT_SETTINGS := {
	"master": 0.8, "sensitivity": 1.0, "fov": 85.0, "fullscreen": false, "vsync": true,
	"quality": 2, "show_fps": false, "max_fps": 4
}
const DEFAULT_PROFILE := {
	"name": "Joueur", "ip": "https://lowpoly.onrender.com", "weapon": 0, "accent": 0, "hat": "", "map": "arena", "mode": 0
}
const DEFAULT_STATS := {
	"kills": 0, "deaths": 0, "matches": 0, "wins": 0, "play_time": 0.0
}

static func load_all() -> Dictionary:
	var result := {
		"settings": DEFAULT_SETTINGS.duplicate(),
		"profile": DEFAULT_PROFILE.duplicate(),
		"stats": DEFAULT_STATS.duplicate()
	}
	var config := ConfigFile.new()
	if config.load(PATH) != OK:
		return result
	for section in result:
		for key in result[section]:
			if config.has_section_key(section, key):
				var value = config.get_value(section, key)
				# On garde le type par défaut pour éviter les valeurs corrompues.
				if typeof(value) == typeof(result[section][key]) or (typeof(value) == TYPE_INT and typeof(result[section][key]) == TYPE_FLOAT):
					result[section][key] = value
	return result

static func save_all(data: Dictionary) -> int:
	var config := ConfigFile.new()
	for section in data:
		for key in data[section]:
			config.set_value(section, key, data[section][key])
	return config.save(PATH)
