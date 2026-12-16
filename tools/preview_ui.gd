extends SceneTree
# Captures de l'interface : écran de démarrage (3 pages), paramètres, puis HUD en jeu.
#   tools/preview_ui.sh [menu|hud|all]

var main
var started := false
var out_dir := ""

func _process(_delta: float) -> bool:
	if not started:
		started = true
		run()
	return false

func shot(file_name: String) -> void:
	await create_timer(0.45).timeout
	var image: Image = root.get_texture().get_image()
	image.save_png("%s/ui_%s.png" % [out_dir, file_name])
	print("OK ", file_name)

func run() -> void:
	var mode := "all"
	for arg in OS.get_cmdline_user_args():
		mode = arg
	out_dir = ProjectSettings.globalize_path("res://tools/previews")
	DirAccess.make_dir_recursive_absolute(out_dir)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1.2).timeout
	if mode == "menu" or mode == "all":
		await shot("menu_jouer")
		main.weapon_select.select(3)
		main.accent_select.select(4)
		main.hat_select.select(maxi(0, main.hat_files.find("cowboy")))
		main._refresh_swatches()
		main._update_backdrop_loadout()
		main.nav_buttons[1].button_pressed = true
		main._show_page("custom")
		await shot("menu_perso")
		main.stats["kills"] = 128
		main.stats["deaths"] = 61
		main.stats["matches"] = 14
		main.stats["wins"] = 9
		main.stats["play_time"] = 5400.0
		main.nav_buttons[2].button_pressed = true
		main._show_page("profile")
		await shot("menu_profil")
		main.nav_buttons[0].button_pressed = true
		main._show_page("play")
		main.map_select.select(1)
		main._show_map_info(1)
		await shot("menu_entrepot")
		main._open_settings()
		await shot("parametres")
		main._close_settings()
	if mode == "hud" or mode == "all":
		await run_hud()
	quit()

func wait_phase(target: int, timeout: float = 20.0) -> void:
	var waited := 0.0
	while main.phase != target and waited < timeout:
		await create_timer(0.1).timeout
		waited += 0.1

func run_hud() -> void:
	main.mode_select.select(1)
	main._host_game()
	# deux joueurs fictifs : un adversaire et un coéquipier (pour le radar et le fil d'éliminations)
	main._server_add_player(2, "Rival", 1, 0, "viking")
	main._server_add_player(3, "Camille", 0, 3, "cap")
	await create_timer(0.5).timeout
	var me = main.players[1]
	await wait_phase(main.Phase.FREEZE)
	await shot("hud_compte_a_rebours")
	await wait_phase(main.Phase.LIVE)
	await create_timer(0.8).timeout
	# coéquipier près du joueur, adversaire en face
	var ally = main.players[3]
	ally.global_position = me.global_position + Vector3(5.0, 0.0, -4.0)
	ally.remote_target_position = ally.global_position
	var foe = main.players[2]
	foe.global_position = me.global_position + Vector3(10.0, 0.0, 6.0)
	foe.remote_target_position = foe.global_position
	main.team_scores = [12, 9]
	main.phase_time_left = 273.0
	await shot("hud_en_jeu")
	# combat : dégâts reçus, éliminations, munitions faibles, touche à la tête
	me.receive_health(38, 2)
	me.ammo = 5
	me.ammo_changed.emit(me.ammo, me.reserve_ammo)
	main.announce_kill(1, 2, 0, true)
	main.announce_kill(3, 2, 1, false)
	main.announce_kill(2, 3, 4, false)
	main.hud.hit_marker(true)
	await create_timer(0.12).timeout
	await shot("hud_combat")
	# rechargement
	me.health = 100
	me.health_changed.emit(100)
	me.ammo = 3
	me._start_reload()
	await create_timer(0.5).timeout
	await shot("hud_rechargement")
	# fin de partie : tableau des scores
	main.team_scores = [30, 17]
	main._server_end_match(0, -1)
	await create_timer(0.6).timeout
	main.roster[1]["kills"] = 14
	main.roster[1]["deaths"] = 6
	main.roster[2]["kills"] = 9
	main.roster[2]["deaths"] = 12
	main.roster[3]["kills"] = 7
	main.roster[3]["deaths"] = 5
	await shot("hud_fin_de_partie")
	main._server_enter_warmup()
	await create_timer(0.4).timeout
	main._set_pause(true)
	await shot("pause")
	main._open_settings()
	await shot("parametres_en_jeu")
