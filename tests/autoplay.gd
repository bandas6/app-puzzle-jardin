extends Node
## Prueba automática: juega varios niveles solo y guarda capturas.
## Uso: godot --path . -- --autoplay   (capturas en la carpeta indicada por SHOT_DIR)

var main: Node


func _ready() -> void:
	if OS.get_environment("SPEED") != "":
		Engine.time_scale = float(OS.get_environment("SPEED"))
	Save.reset()
	if OS.get_environment("START_LVL") != "":
		Save.data.lvl = int(OS.get_environment("START_LVL"))
	if OS.get_environment("START_SKIN") != "":
		Save.data.skin = OS.get_environment("START_SKIN")
		Save.data.skins.append(Save.data.skin)
	main._build()  # el guardado anterior pudo dejar otro estilo
	await get_tree().process_frame
	main.home.refresh()
	await get_tree().create_timer(1.0).timeout
	await _shot("01_inicio")
	var home = main.home
	var game = main.game
	if OS.get_environment("SHOT_SETTINGS") != "":
		home._show_settings()
		await get_tree().create_timer(0.6).timeout
		await _shot("00_ajustes")
		home._overlay.hide()
	var rounds := int(OS.get_environment("ROUNDS")) if OS.get_environment("ROUNDS") != "" else 4
	for round in rounds:
		var before: int = Save.level()
		home.play_btn.pressed.emit()
		await get_tree().create_timer(1.6).timeout
		var guard := 0
		while not game.over and guard < 60:
			guard += 1
			game.board.tap(_best(game.board))
			await get_tree().create_timer(1.0).timeout
			if round == 0 and guard == 2:
				await _shot("02_juego")
		await get_tree().create_timer(1.6).timeout
		var won: bool = Save.level() > before
		print("RONDA ", round, " nivel ", before, " ganado=", won, " movimientos_restantes=", game.moves, " estrellas=", Save.stars(), " metas=", game.spec.goals.map(func(g): return "%d:%d/%d" % [g.k, g.got, g.need]), " mov=", game.spec.moves)
		if round == 0:
			await _shot("03_resultado")
		game._go_home()
		await get_tree().create_timer(0.6).timeout
	Save.data.stars = 12
	home.refresh()
	for d in home.ZONES[home._zone].deco.slice(0, 4):
		home._buy(d)
		await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(1.0).timeout
	await _shot("04_jardin")
	main.home._show_ranking()
	await get_tree().create_timer(0.5).timeout
	await _shot("04b_clasificacion")
	main.home._overlay.hide()
	if OS.get_environment("SKIN_TEST") != "":
		await _skin_test()
	print("AUTOPLAY OK")
	get_tree().quit()


func _best(b) -> int:
	# Bot sencillo: prioriza fichas que sirven para las metas pendientes.
	var need := {}
	for g in main.game.spec.goals:
		if g.got < g.need:
			need[g.k] = true
	var best := 0
	var best_score := -1.0
	for i in b.grid.size():
		var t = b.grid[i]
		if t == null:
			continue
		if b.is_special(t.k):
			return i
		if b.is_color(t.k):
			var grp: Array = b._group(i)
			if grp.size() < 2:
				continue
			var score := float(grp.size()) * 0.3
			if need.has(t.k):
				score += grp.size()
			if grp.size() >= 5:
				score += 2.0
			for j in grp:
				for m in b._nb(j):
					var mk: int = b.grid[m].k
					if mk == b.WEED and need.has(b.WEED):
						score += 1.5
					elif (mk == b.STONE or mk == b.CRACKED) and need.has(b.STONE):
						score += 1.5 if mk == b.CRACKED else 1.0
			if score > best_score:
				best_score = score
				best = i
	return best


func _shot(name: String) -> void:
	var dir := OS.get_environment("SHOT_DIR")
	if dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join(name + ".png"))


## Comprueba el desbloqueo de estilos con estrellas.
func _skin_test() -> void:
	Save.data.stars = 9
	main.home.refresh()
	main.home._pick_skin("pixel")  # cuesta 12: no alcanza
	assert(not Skins.owns("pixel") and Save.stars() == 9, "no debía desbloquear pixel")
	var scroll: ScrollContainer = main.home.find_children("*", "ScrollContainer", true, false)[0]
	scroll.scroll_vertical = 1450
	await get_tree().create_timer(0.6).timeout
	await _shot("05_estilos")
	main.home._pick_skin("noche")  # cuesta 8
	await get_tree().create_timer(0.8).timeout
	assert(Skins.current_id() == "noche" and Save.stars() == 1, "noche debía quedar desbloqueado y en uso")
	await _shot("06_noche_desbloqueado")
	main.home._show_settings()
	await get_tree().create_timer(0.6).timeout
	await _shot("07_ajustes")
	print("ESTILOS OK: estrellas=", Save.stars(), " estilos=", Save.data.skins)
