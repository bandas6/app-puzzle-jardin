extends Control
## Pantalla de juego: metas, movimientos, tablero y ventanas de resultado.

signal exit_requested

const Board := preload("res://scripts/board.gd")

var safe_top := 0.0
var board: Board
var spec: Dictionary = {}
var moves := 0
var over := true
var ad_used := false

var _frame: NinePatchRect
var _area: Control
var _lvl: Label
var _score_lbl: Label
var score := 0
var _moves_lbl: Label
var _moves_panel: PanelContainer
var _goals_box: HBoxContainer
var _assist: Label
var _overlay: Control
var _popup: VBoxContainer
var _chips: Array = []
var _tex := {}
var _star: Texture2D
var _star_empty: Texture2D
var _check: Texture2D


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for k in [0, 1, 2, 3, 4, Board.WEED, Board.STONE]:
		_tex[k] = Skins.tile(k)
	_star = load("res://assets/ui/star.svg")
	_star_empty = load("res://assets/ui/star_empty.svg")
	_check = load("res://assets/ui/check.svg")

	var bg := TextureRect.new()
	bg.texture = load(Skins.file("bg_game.svg"))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg)
	if Skins.cur().pixel:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 22)
	margin.add_theme_constant_override("margin_top", int(18 + safe_top))
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	margin.add_child(v)

	# Barra superior: volver, nivel, movimientos
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	v.add_child(top)
	var back := Button.new()
	back.theme_type_variation = "IconButton"
	back.icon = load("res://assets/ui/back.svg")
	back.custom_minimum_size = Vector2(92, 92)
	back.expand_icon = true
	back.pressed.connect(request_back)
	top.add_child(back)
	var ribbon := PanelContainer.new()
	ribbon.theme_type_variation = "Pill"
	ribbon.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(ribbon)
	var rv := VBoxContainer.new()
	rv.alignment = BoxContainer.ALIGNMENT_CENTER
	rv.add_theme_constant_override("separation", -6)
	ribbon.add_child(rv)
	_lvl = Label.new()
	_lvl.theme_type_variation = "H3"
	_lvl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(_lvl)
	_score_lbl = Label.new()
	_score_lbl.theme_type_variation = "H2"
	_score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(_score_lbl)
	_moves_panel = PanelContainer.new()
	_moves_panel.theme_type_variation = "Wood"
	_moves_panel.custom_minimum_size = Vector2(132, 0)
	top.add_child(_moves_panel)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", -10)
	_moves_panel.add_child(mv)
	_moves_lbl = Label.new()
	_moves_lbl.theme_type_variation = "Moves"
	_moves_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mv.add_child(_moves_lbl)
	var ms := Label.new()
	ms.theme_type_variation = "MovesSmall"
	ms.text = "movimientos"
	ms.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mv.add_child(ms)

	# Metas
	var gp := PanelContainer.new()
	gp.theme_type_variation = "Goals"
	v.add_child(gp)
	_goals_box = HBoxContainer.new()
	_goals_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_goals_box.add_theme_constant_override("separation", 26)
	gp.add_child(_goals_box)

	_assist = Label.new()
	_assist.theme_type_variation = "Assist"
	_assist.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_assist)

	# Tablero dentro de un marco de madera
	_area = Control.new()
	_area.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(_area)
	_frame = NinePatchRect.new()
	_frame.texture = load(Skins.file("board_frame.svg"))
	for side in ["left", "right", "top"]:
		_frame.set("patch_margin_" + side, 50)
	_frame.patch_margin_bottom = 58
	_frame.mouse_filter = MOUSE_FILTER_IGNORE
	_area.add_child(_frame)
	board = Board.new()
	_area.add_child(board)
	_area.resized.connect(_layout_board)
	board.move_made.connect(_on_move)
	board.settled.connect(_on_settled)
	board.shuffled.connect(func(): _float_text("¡A mezclar!", board.size / 2))

	var tip := Label.new()
	tip.theme_type_variation = "Small"
	tip.text = "Toca 2 o más iguales  ·  5 = bomba  ·  7 = rayo"
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_color_override("font_color", Color.WHITE)
	tip.add_theme_constant_override("outline_size", 8)
	tip.add_theme_color_override("font_outline_color", Skins.col("tip_outline"))
	v.add_child(tip)

	# Ventana emergente reutilizable
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_overlay.hide()
	add_child(_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.14, 0.07, 0.62)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_overlay.add_child(center)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(580, 0)
	center.add_child(pc)
	_popup = VBoxContainer.new()
	_popup.add_theme_constant_override("separation", 18)
	pc.add_child(_popup)


func _layout_board() -> void:
	var a := _area.size
	var bw := minf(a.x - 56.0, (a.y - 70.0) * float(Board.W) / Board.H)
	bw = clampf(bw, 100.0, 760.0)
	var bh := bw * Board.H / Board.W
	var x := (a.x - bw) / 2.0
	var y := (a.y - bh - 14.0) / 2.0
	board.position = Vector2(x, y)
	board.size = Vector2(bw, bh)
	_frame.position = Vector2(x - 28, y - 28)
	_frame.size = Vector2(bw + 56, bh + 70)


func start_level(n: int) -> void:
	spec = LevelGen.make(n, Save.skill(), Save.get_fails(n))
	moves = spec.moves
	score = 0
	over = false
	ad_used = false
	_overlay.hide()
	_lvl.text = ("Nivel %d · difícil" % n) if spec.hard else ("Nivel %d" % n)
	_assist.text = ("Ayuda adaptativa: +%d movimientos" % spec.bonus) if spec.bonus > 0 else ""
	_build_goals()
	_update_hud()
	if spec.pos == 1 and n > 1:
		Monetization.notice.emit("Capítulo %d: %s\n%s" % [spec.chapter + 1, LevelGen.chapter_name(spec.chapter), LevelGen.chapter_intro(spec.chapter)])
	Save.log_event("nivel_inicio", "N%d%s" % [n, (" +%d ayuda" % spec.bonus) if spec.bonus > 0 else ""])
	await get_tree().process_frame
	_layout_board()
	board.new_level(spec.colors, spec.weeds, spec.stones)


func _goal_icon(k: int, px: int) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = _tex[k]
	tr.custom_minimum_size = Vector2(px, px)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return tr


func _build_goals() -> void:
	for c in _goals_box.get_children():
		c.queue_free()
	_chips.clear()
	for g in spec.goals:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var icon := _goal_icon(g.k, 70)
		h.add_child(icon)
		var lbl := Label.new()
		lbl.theme_type_variation = "Goal"
		h.add_child(lbl)
		var ok := TextureRect.new()
		ok.texture = _check
		ok.custom_minimum_size = Vector2(46, 46)
		ok.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ok.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ok.hide()
		h.add_child(ok)
		_goals_box.add_child(h)
		_chips.append({"g": g, "lbl": lbl, "ok": ok, "icon": icon})


func _update_hud() -> void:
	_moves_lbl.text = str(moves)
	_score_lbl.text = "%s pts" % fmt(score)
	_moves_lbl.add_theme_color_override("font_color", Color("#ffd0c8") if moves <= 3 else Color.WHITE)
	for c in _chips:
		var done: bool = c.g.got >= c.g.need
		c.lbl.text = "%d" % maxi(0, c.g.need - c.g.got)
		c.lbl.visible = not done
		c.ok.visible = done


## Puntos: 10 por ficha, más un 15 % por cada ficha del grupo pasada la segunda,
## 30 por obstáculo y 100 por crear bomba o rayo.
func move_points(counts: Dictionary, group_size: int, special: int) -> int:
	var tiles := 0
	var obst := 0
	for k in counts:
		if Board.is_color(k) or Board.is_special(k):
			tiles += counts[k]
		else:
			obst += counts[k]
	var mult := 1.0 + 0.15 * maxi(0, group_size - 2)
	return int(round(10 * tiles * mult)) + obst * 30 + (100 if special != -1 else 0)


func _on_move(counts: Dictionary, group_size: int, special: int, at: Vector2) -> void:
	moves -= 1
	var pts := move_points(counts, group_size, special)
	score += pts
	_bounce(_score_lbl)
	for c in _chips:
		var add: int = counts.get(c.g.k, 0)
		if add > 0 and c.g.got < c.g.need:
			c.g.got += add
			_bounce(c.icon)
	_update_hud()
	if moves <= 3:
		_bounce(_moves_panel)
	if group_size >= 7:
		_float_text("¡Increíble!  +%d" % pts, at)
	elif group_size >= 5:
		_float_text("¡Genial!  +%d" % pts, at)
	elif pts >= 60:
		_float_text("+%d" % pts, at)


func _on_settled() -> void:
	if over:
		return
	if spec.goals.all(func(g): return g.got >= g.need):
		_win()
	elif moves <= 0:
		_lose()


func _win() -> void:
	over = true
	board.lock()
	var n: int = spec.n
	var ratio := float(moves) / float(spec.base)
	var st := 3 if ratio >= 0.3 else (2 if ratio >= 0.12 else 1)
	Save.record_win(n, st, ratio)
	var moves_bonus := moves * 60
	var final := int(round((score + moves_bonus) * (1.5 if spec.hard else 1.0)))
	var record := Save.record_score(n, final)
	Ranking.submit(Save.total_score())
	Save.log_event("nivel_ganado", "N%d ★%d, sobraron %d" % [n, st, moves])
	Sfx.play("win")
	await get_tree().create_timer(0.4).timeout
	_popup_clear()
	_popup_label("¡Nivel %d superado!" % n, "H2")
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	_popup.add_child(row)
	var stars := []
	for i in 3:
		var tr := TextureRect.new()
		tr.texture = _star if i < st else _star_empty
		tr.custom_minimum_size = Vector2(130, 130)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.pivot_offset = Vector2(65, 65)
		tr.scale = Vector2.ZERO
		row.add_child(tr)
		stars.append(tr)
	var pts_lbl := _popup_label("%s puntos" % fmt(final), "H2")
	var detail := "Jugadas %s + movimientos sobrantes %s" % [fmt(score), fmt(moves_bonus)]
	if spec.hard:
		detail += " · ×1,5 nivel difícil"
	_popup_label(detail, "Small")
	if record:
		_popup_label("¡Récord en este nivel! Total: %s" % fmt(Save.total_score()), "Assist")
	_popup_label("Ganaste %d estrella%s para tu jardín." % [st, "s" if st > 1 else ""], "")
	_popup_button("Siguiente nivel", "BigButton", _next)
	_popup_button("Decorar el jardín", "AltButton", _go_home)
	_overlay.show()
	var tc := create_tween()
	tc.tween_method(func(v: float): pts_lbl.text = "%s puntos" % fmt(int(v)), float(score), float(final), 0.9)
	var tw := create_tween()
	for i in 3:
		tw.tween_property(stars[i], "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if i < st:
			tw.parallel().tween_callback(Sfx.play.bind("coin", 1.0 + i * 0.15))


## 12345 → "12.345"
static func fmt(v: int) -> String:
	return UITheme.fmt(v)


func _lose() -> void:
	over = true
	board.lock()
	var n: int = spec.n
	Save.record_fail(n)
	Save.log_event("nivel_perdido", "N%d intento %d" % [n, Save.get_fails(n)])
	Sfx.play("lose")
	await get_tree().create_timer(0.3).timeout
	_show_lose_popup()


func _show_lose_popup() -> void:
	var n: int = spec.n
	_popup_clear()
	_popup_label("¡Casi lo logras!", "H2")
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	_popup.add_child(row)
	for g in spec.goals:
		if g.got < g.need:
			row.add_child(_goal_icon(g.k, 64))
			var l := Label.new()
			l.theme_type_variation = "Goal"
			l.text = "faltan %d" % (g.need - g.got)
			row.add_child(l)
	if not ad_used:
		_popup_button("Ver anuncio: +5 movimientos", "SunButton", _ad_continue)
	_popup_button("Reintentar", "Button", func(): start_level(n))
	_popup_button("Volver al jardín", "AltButton", _go_home)
	_popup_label("Al reintentar tendrás +%d movimientos (dificultad adaptativa)." % mini(6, Save.get_fails(n) * 2), "Small")
	_overlay.show()


func _ad_continue() -> void:
	_overlay.hide()
	Monetization.show_rewarded(func():
		moves += 5
		ad_used = true
		over = false
		board.locked = false
		_update_hud()
		_bounce(_moves_panel)
		Save.log_event("recompensa", "+5 movimientos"),
	_show_lose_popup)


func _next() -> void:
	_overlay.hide()
	Monetization.maybe_interstitial(func(): start_level(Save.level()))


func _go_home() -> void:
	_overlay.hide()
	board.lock()
	exit_requested.emit()


## Botón atrás de Android o flecha de la pantalla.
func request_back() -> void:
	if Monetization.busy:
		return
	if not over:
		Save.log_event("nivel_abandonado", "N%d" % spec.n)
		over = true
	_go_home()


func _popup_clear() -> void:
	for c in _popup.get_children():
		c.queue_free()


func _popup_label(txt: String, variation: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.theme_type_variation = variation
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_popup.add_child(l)
	return l


func _popup_button(txt: String, variation: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = txt
	b.theme_type_variation = variation
	b.custom_minimum_size = Vector2(0, 96)
	b.pressed.connect(func():
		Sfx.play("tap")
		cb.call())
	_popup.add_child(b)


func _bounce(node: Control) -> void:
	node.pivot_offset = node.size / 2
	var tw := create_tween()
	tw.tween_property(node, "scale", Vector2(1.18, 1.18), 0.08)
	tw.tween_property(node, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _float_text(txt: String, at: Vector2) -> void:
	var l := Label.new()
	l.text = txt
	l.theme_type_variation = "Float"
	_area.add_child(l)
	l.reset_size()
	l.position = board.position + at - l.size / 2
	l.position.x = clampf(l.position.x, 0, _area.size.x - l.size.x)
	l.pivot_offset = l.size / 2
	l.scale = Vector2(0.4, 0.4)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "position:y", l.position.y - 90, 0.6)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.25)
	tw.tween_callback(l.queue_free)
