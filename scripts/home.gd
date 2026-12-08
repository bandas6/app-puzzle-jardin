extends Control
## Pantalla de inicio: el jardín, el botón de jugar y la tienda de decoraciones.

signal play_pressed

## Zonas del jardín. Cada una se abre al llegar a su nivel (el inicio de un capítulo).
const ZONES := [
	{"id": "jardin", "name": "El jardín", "bg": "garden_bg", "level": 1, "deco": [
		{"id": "cerca", "name": "Cerca de madera", "cost": 2, "pos": Vector2(0, 250)},
		{"id": "flores", "name": "Cantero de flores", "cost": 2, "pos": Vector2(20, 420)},
		{"id": "arbol", "name": "Árbol frutal", "cost": 3, "pos": Vector2(10, 60)},
		{"id": "banca", "name": "Banca", "cost": 3, "pos": Vector2(200, 330)},
		{"id": "farol", "name": "Farol", "cost": 4, "pos": Vector2(440, 190)},
		{"id": "fuente", "name": "Fuente", "cost": 5, "pos": Vector2(520, 250)},
		{"id": "mesa", "name": "Mesa con sombrilla", "cost": 5, "pos": Vector2(510, 390)},
		{"id": "gato", "name": "Gato vecino", "cost": 6, "pos": Vector2(330, 450)},
	]},
	{"id": "estanque", "name": "El estanque", "bg": "garden_bg_estanque", "level": 16, "deco": [
		{"id": "nenufares", "name": "Nenúfares", "cost": 4, "pos": Vector2(380, 430)},
		{"id": "juncos", "name": "Juncos", "cost": 4, "pos": Vector2(560, 300)},
		{"id": "rana", "name": "Rana", "cost": 5, "pos": Vector2(600, 462)},
		{"id": "muelle", "name": "Muelle", "cost": 5, "pos": Vector2(110, 440)},
		{"id": "pajarera", "name": "Casita de pájaros", "cost": 6, "pos": Vector2(30, 140)},
		{"id": "patos", "name": "Patos", "cost": 6, "pos": Vector2(170, 372)},
		{"id": "puente", "name": "Puente", "cost": 7, "pos": Vector2(230, 330)},
		{"id": "sauce", "name": "Sauce llorón", "cost": 8, "pos": Vector2(450, 20)},
	]},
	{"id": "huerto", "name": "El huerto", "bg": "garden_bg_huerto", "level": 31, "deco": [
		{"id": "regadera", "name": "Regadera", "cost": 6, "pos": Vector2(330, 470)},
		{"id": "calabazas", "name": "Calabazas", "cost": 6, "pos": Vector2(90, 400)},
		{"id": "tomates", "name": "Tomateras", "cost": 7, "pos": Vector2(560, 300)},
		{"id": "gallina", "name": "Gallina", "cost": 7, "pos": Vector2(230, 300)},
		{"id": "carretilla", "name": "Carretilla", "cost": 8, "pos": Vector2(480, 440)},
		{"id": "girasoles", "name": "Girasoles", "cost": 8, "pos": Vector2(530, 110)},
		{"id": "espantapajaros", "name": "Espantapájaros", "cost": 9, "pos": Vector2(300, 150)},
		{"id": "cobertizo", "name": "Cobertizo", "cost": 10, "pos": Vector2(20, 90)},
	]},
]

var safe_top := 0.0
var play_btn: Button
var _stars_lbl: Label
var _garden: Control
var _stage: Control
var _deco_nodes := {}
var _deco_tex := {}
var _shop: GridContainer
var _skins_grid: GridContainer
var _noads: Button
var _empty: CenterContainer
var _zone := 0
var _tabs: HBoxContainer
var _shop_title: Label
var _chapter_lbl: Label
var _overlay: Control
var _popup: VBoxContainer
var _reset_armed := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Skins.col("home_bg")
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.add_theme_constant_override("separation", 0)
	add_child(v)

	# Barra superior
	var tm := MarginContainer.new()
	tm.add_theme_constant_override("margin_left", 24)
	tm.add_theme_constant_override("margin_right", 24)
	tm.add_theme_constant_override("margin_top", int(14 + safe_top))
	tm.add_theme_constant_override("margin_bottom", 10)
	v.add_child(tm)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	tm.add_child(top)
	var logo := Label.new()
	logo.text = "Brotes"
	logo.theme_type_variation = "Logo"
	logo.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(logo)
	var gear := _icon_button("res://assets/ui/gear.svg")
	gear.pressed.connect(_show_settings)
	top.add_child(gear)
	var trophy := _icon_button("res://assets/ui/trophy.svg")
	trophy.pressed.connect(_show_ranking)
	top.add_child(trophy)
	var pill := PanelContainer.new()
	pill.theme_type_variation = "Pill"
	top.add_child(pill)
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 6)
	pill.add_child(ph)
	var st := TextureRect.new()
	st.texture = load("res://assets/ui/star.svg")
	st.custom_minimum_size = Vector2(52, 52)
	st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ph.add_child(st)
	_stars_lbl = Label.new()
	_stars_lbl.theme_type_variation = "H2"
	_stars_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ph.add_child(_stars_lbl)

	# Jardín (escena de 720x560 que se escala al ancho de la pantalla)
	_garden = Control.new()
	_garden.clip_contents = true
	v.add_child(_garden)
	_stage = Control.new()
	_stage.size = Vector2(720, 560)
	_stage.mouse_filter = MOUSE_FILTER_IGNORE
	_garden.add_child(_stage)
	_stage.modulate = Skins.col("garden_tint")
	_zone = _last_open_zone()
	_build_stage()
	_garden.resized.connect(_fit_garden)

	# Zona desplazable: jugar + tienda
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var sm := MarginContainer.new()
	sm.size_flags_horizontal = SIZE_EXPAND_FILL
	for side in ["left", "right"]:
		sm.add_theme_constant_override("margin_" + side, 24)
	sm.add_theme_constant_override("margin_top", 22)
	sm.add_theme_constant_override("margin_bottom", 40)
	scroll.add_child(sm)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 18)
	sm.add_child(sv)
	play_btn = Button.new()
	play_btn.theme_type_variation = "BigButton"
	play_btn.custom_minimum_size = Vector2(0, 124)
	play_btn.pressed.connect(func():
		Sfx.play("tap")
		play_pressed.emit())
	sv.add_child(play_btn)
	_chapter_lbl = Label.new()
	_chapter_lbl.theme_type_variation = "Small"
	_chapter_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(_chapter_lbl)
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 10)
	sv.add_child(_tabs)
	_shop_title = Label.new()
	_shop_title.theme_type_variation = "H2"
	sv.add_child(_shop_title)
	_shop = GridContainer.new()
	_shop.columns = 2
	_shop.add_theme_constant_override("h_separation", 16)
	_shop.add_theme_constant_override("v_separation", 16)
	sv.add_child(_shop)
	var sh := Label.new()
	sh.text = "Estilos de arte"
	sh.theme_type_variation = "H2"
	sv.add_child(sh)
	var sd := Label.new()
	sd.text = "Cambia el aspecto de todo el juego. Se desbloquean con estrellas."
	sd.theme_type_variation = "Small"
	sd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sv.add_child(sd)
	_skins_grid = GridContainer.new()
	_skins_grid.columns = 2
	_skins_grid.add_theme_constant_override("h_separation", 16)
	_skins_grid.add_theme_constant_override("v_separation", 16)
	sv.add_child(_skins_grid)
	var nc := PanelContainer.new()
	nc.theme_type_variation = "Card"
	sv.add_child(nc)
	var nh := HBoxContainer.new()
	nh.add_theme_constant_override("separation", 14)
	nc.add_child(nh)
	var nv := VBoxContainer.new()
	nv.size_flags_horizontal = SIZE_EXPAND_FILL
	nh.add_child(nv)
	var nt := Label.new()
	nt.text = "Quitar anuncios"
	nt.theme_type_variation = "H3"
	nv.add_child(nt)
	var nd := Label.new()
	nd.text = "Sin anuncios entre niveles. Los recompensados siguen disponibles."
	nd.theme_type_variation = "Small"
	nd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nv.add_child(nd)
	_noads = Button.new()
	_noads.theme_type_variation = "SunButton"
	_noads.custom_minimum_size = Vector2(190, 90)
	_noads.size_flags_vertical = SIZE_SHRINK_CENTER
	_noads.pressed.connect(func(): Monetization.buy_remove_ads(func(_ok): refresh()))
	nh.add_child(_noads)
	var note := Label.new()
	note.visible = not (Monetization.ads_native or Monetization.billing_native)
	note.text = "Versión de PC: los anuncios y la compra son simulados; no se cobra nada."
	note.theme_type_variation = "Small"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(note)

	_build_overlay()
	Monetization.price_changed.connect(func(_p): refresh())
	Monetization.remove_ads_changed.connect(func(): refresh())
	refresh()


func _icon_button(path: String) -> Button:
	var b := Button.new()
	b.theme_type_variation = "IconButton"
	b.icon = load(path)
	b.expand_icon = true
	b.custom_minimum_size = Vector2(84, 84)
	return b


func zone_open(z: int) -> bool:
	return Save.level() >= int(ZONES[z].level)


func _last_open_zone() -> int:
	var z := 0
	for i in ZONES.size():
		if zone_open(i):
			z = i
	return z


func _deco() -> Array:
	return ZONES[_zone].deco


## Dibuja la zona actual del jardín: fondo y decoraciones (ocultas hasta comprarlas).
func _build_stage() -> void:
	for c in _stage.get_children():
		c.queue_free()
	_deco_nodes.clear()
	var gbg := TextureRect.new()
	gbg.texture = load("res://assets/garden/%s.svg" % ZONES[_zone].bg)
	gbg.mouse_filter = MOUSE_FILTER_IGNORE
	_stage.add_child(gbg)
	var order: Array = _deco().duplicate()
	for d in order:
		_deco_tex[d.id] = load("res://assets/garden/deco_%s.svg" % d.id)
	order.sort_custom(func(a, b): return a.pos.y + _deco_tex[a.id].get_height() < b.pos.y + _deco_tex[b.id].get_height())
	for d in order:
		var tr := TextureRect.new()
		tr.texture = _deco_tex[d.id]
		tr.position = d.pos
		tr.pivot_offset = Vector2(tr.texture.get_width() / 2.0, tr.texture.get_height())
		tr.mouse_filter = MOUSE_FILTER_IGNORE
		_stage.add_child(tr)
		_deco_nodes[d.id] = tr
	_empty = CenterContainer.new()
	_empty.position = Vector2(0, 462)
	_empty.size = Vector2(720, 80)
	_stage.add_child(_empty)
	var ep := PanelContainer.new()
	ep.theme_type_variation = "Pill"
	_empty.add_child(ep)
	var el := Label.new()
	el.text = "Gana estrellas para decorar %s" % ZONES[_zone].name.to_lower()
	el.theme_type_variation = "H3"
	ep.add_child(el)


func _set_zone(z: int) -> void:
	if z == _zone or not zone_open(z):
		return
	Sfx.play("tap")
	_zone = z
	_build_stage()
	refresh()


func _fit_garden() -> void:
	var s := _garden.size.x / 720.0
	_stage.scale = Vector2(s, s)
	_garden.custom_minimum_size.y = 560.0 * s


func refresh(grow_id: String = "") -> void:
	_stars_lbl.text = str(Save.stars())
	play_btn.text = "Jugar  ·  Nivel %d" % Save.level()
	var lv := Save.level()
	var ch := LevelGen.chapter_of(lv)
	_chapter_lbl.text = "Capítulo %d: %s  ·  nivel %d de %d%s" % [ch + 1, LevelGen.chapter_name(ch),
		LevelGen.pos_in_chapter(lv), LevelGen.PER_CHAPTER, "  ·  difícil" if LevelGen.is_hard(lv) else ""]
	var owned_any := false
	_refresh_tabs()
	var zd: Array = _deco()
	var done := zd.all(func(d): return Save.owns(d.id))
	_shop_title.text = ("%s: ¡completo!" if done else "Decora %s") % (ZONES[_zone].name if done else ZONES[_zone].name.to_lower())
	for d in zd:
		var own := Save.owns(d.id)
		_deco_nodes[d.id].visible = own
		owned_any = owned_any or own
	_empty.visible = not owned_any
	_noads.text = "Comprado" if Save.data.no_ads else Monetization.remove_ads_price
	_noads.disabled = Save.data.no_ads
	for c in _shop.get_children():
		c.queue_free()
	for d in zd:
		_shop.add_child(_card(d))
	for c in _skins_grid.get_children():
		c.queue_free()
	for id in Skins.ORDER:
		_skins_grid.add_child(_skin_card(id))
	if grow_id != "":
		_grow(grow_id)


func _card(d: Dictionary) -> Control:
	var own := Save.owns(d.id)
	var card := PanelContainer.new()
	card.theme_type_variation = "Card"
	card.size_flags_horizontal = SIZE_EXPAND_FILL
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	card.add_child(cv)
	var th := TextureRect.new()
	th.texture = _deco_tex[d.id]
	th.custom_minimum_size = Vector2(0, 110)
	th.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	th.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cv.add_child(th)
	var name := Label.new()
	name.text = d.name
	name.theme_type_variation = "H3"
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cv.add_child(name)
	if own:
		var l := Label.new()
		l.text = "En tu jardín"
		l.theme_type_variation = "Assist"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size = Vector2(0, 80)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cv.add_child(l)
	else:
		var b := Button.new()
		b.text = "Poner · %d" % d.cost
		b.icon = load("res://assets/ui/star.svg")
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.custom_minimum_size = Vector2(0, 84)
		b.disabled = Save.stars() < d.cost
		b.pressed.connect(_buy.bind(d))
		cv.add_child(b)
	return card


## Tarjeta de un estilo: muestra 3 fichas, el nombre y Usar / En uso / Desbloquear.
func _refresh_tabs() -> void:
	for c in _tabs.get_children():
		c.queue_free()
	var seen := int(Save.data.get("zone_seen", 0))
	for i in ZONES.size():
		var b := Button.new()
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 76)
		b.clip_text = true
		if zone_open(i):
			var z: Dictionary = ZONES[i]
			var have := 0
			for d in z.deco:
				if Save.owns(d.id):
					have += 1
			var nm: String = z.name.trim_prefix("El ")
			b.text = "%s %d/%d" % [nm.left(1).to_upper() + nm.substr(1), have, z.deco.size()]
			b.add_theme_font_size_override("font_size", int(26 * UITheme.fscale))
			b.theme_type_variation = "Button" if i == _zone else "AltButton"
			b.pressed.connect(_set_zone.bind(i))
		else:
			b.text = "Nivel %d" % ZONES[i].level
			b.theme_type_variation = "AltButton"
			b.add_theme_font_size_override("font_size", int(26 * UITheme.fscale))
			b.disabled = true
		_tabs.add_child(b)
	# aviso cuando se abre una zona nueva
	var last := _last_open_zone()
	if last > seen:
		Save.data.zone_seen = last
		Save.save()
		if seen >= 0 and Save.level() > 1:
			Monetization.notice.emit("¡Nueva zona del jardín: %s!" % ZONES[last].name)
			if _zone != last:
				_zone = last
				_build_stage()
				call_deferred("refresh")


func _skin_card(id: String) -> Control:
	var info: Dictionary = Skins.LIST[id]
	var card := PanelContainer.new()
	card.theme_type_variation = "Card"
	card.size_flags_horizontal = SIZE_EXPAND_FILL
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	card.add_child(cv)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	row.custom_minimum_size = Vector2(0, 76)
	cv.add_child(row)
	for k in [0, 1, 2]:
		var t := TextureRect.new()
		t.texture = Skins.tile(k, id)
		t.custom_minimum_size = Vector2(70, 70)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if info.pixel:
			t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if not Skins.owns(id):
			t.modulate = Color(1, 1, 1, 0.55)
		row.add_child(t)
	var name := Label.new()
	name.text = info.name
	name.theme_type_variation = "H3"
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cv.add_child(name)
	var desc := Label.new()
	desc.text = info.desc
	desc.theme_type_variation = "Small"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(0, 62)
	cv.add_child(desc)
	if id == Skins.current_id():
		var l := Label.new()
		l.text = "En uso"
		l.theme_type_variation = "Assist"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.custom_minimum_size = Vector2(0, 84)
		cv.add_child(l)
	else:
		cv.add_child(_skin_button(id, 84))
	return card


## Botón para usar un estilo, o para desbloquearlo con estrellas si aún no es tuyo.
func _skin_button(id: String, h: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, h)
	if Skins.owns(id):
		b.text = "Usar"
		b.theme_type_variation = "AltButton"
	else:
		b.text = "Obtener · %d" % Skins.cost(id)
		b.icon = load("res://assets/ui/star.svg")
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 40)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.disabled = Save.stars() < Skins.cost(id)
	b.pressed.connect(_pick_skin.bind(id))
	return b


func _pick_skin(id: String) -> void:
	var was_locked := not Skins.owns(id)
	if not Skins.unlock(id):
		return
	Sfx.play("coin" if was_locked else "tap")
	Save.data.skin = id
	Save.log_event("estilo", id)
	Save.save()
	_overlay.hide()
	if was_locked:
		Monetization.notice.emit("¡Estilo %s desbloqueado!" % Skins.LIST[id].name)
	skin_changed.emit()


func _buy(d: Dictionary) -> void:
	if Save.buy_deco(d.id, d.cost):
		Save.log_event("decoracion", d.name)
		Sfx.play("coin")
		refresh(d.id)


func _grow(id: String) -> void:
	var n: TextureRect = _deco_nodes[id]
	n.scale = Vector2.ZERO
	var tw := create_tween()
	tw.tween_property(n, "scale", Vector2(1.08, 1.08), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "scale", Vector2.ONE, 0.15)
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/fx/spark.svg")
	p.position = n.position + n.size / 2
	p.one_shot = true
	p.amount = 18
	p.explosiveness = 0.9
	p.lifetime = 0.9
	p.spread = 180.0
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 280.0
	p.gravity = Vector2(0, 300)
	p.scale_amount_min = 0.4
	p.scale_amount_max = 0.9
	p.color = Color("#ffe066")
	_stage.add_child(p)
	p.emitting = true
	get_tree().create_timer(1.5).timeout.connect(p.queue_free)


signal skin_changed


## Ajustes: estilo de arte, sonido y privacidad de anuncios.
func _show_settings() -> void:
	for c in _popup.get_children():
		c.queue_free()
	var t := Label.new()
	t.text = "Ajustes"
	t.theme_type_variation = "H2"
	_popup.add_child(t)
	var st := Label.new()
	st.text = "Estilo de arte"
	st.theme_type_variation = "H3"
	_popup.add_child(st)
	for id in Skins.ORDER:
		var info: Dictionary = Skins.LIST[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var ic := TextureRect.new()
		ic.texture = Skins.tile(0, id)
		ic.custom_minimum_size = Vector2(64, 64)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.size_flags_vertical = SIZE_SHRINK_CENTER
		row.add_child(ic)
		var nl := Label.new()
		nl.text = info.name
		nl.theme_type_variation = "H3"
		nl.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(nl)
		if id == Skins.current_id():
			var l := Label.new()
			l.text = "En uso"
			l.theme_type_variation = "Assist"
			l.custom_minimum_size = Vector2(150, 76)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			row.add_child(l)
		else:
			var b := _skin_button(id, 76)
			b.custom_minimum_size.x = 230 if not Skins.owns(id) else 150
			row.add_child(b)
		_popup.add_child(row)
	var snd := Button.new()
	snd.theme_type_variation = "AltButton"
	snd.custom_minimum_size = Vector2(0, 84)
	snd.text = "Sonido: " + ("sí" if Save.data.sound else "no")
	snd.pressed.connect(func():
		Save.data.sound = not Save.data.sound
		Save.save()
		Sfx.play("tap")
		snd.text = "Sonido: " + ("sí" if Save.data.sound else "no"))
	_popup.add_child(snd)
	if Monetization.privacy_options_required:
		var pv := Button.new()
		pv.theme_type_variation = "AltButton"
		pv.custom_minimum_size = Vector2(0, 84)
		pv.text = "Privacidad de anuncios"
		pv.pressed.connect(Monetization.show_privacy_options)
		_popup.add_child(pv)
	var met := Button.new()
	met.theme_type_variation = "AltButton"
	met.custom_minimum_size = Vector2(0, 84)
	met.text = "Panel del prototipo"
	met.pressed.connect(_show_metrics)
	_popup.add_child(met)
	var close := Button.new()
	close.text = "Cerrar"
	close.custom_minimum_size = Vector2(0, 90)
	close.pressed.connect(_overlay.hide)
	_popup.add_child(close)
	_overlay.show()


func _build_overlay() -> void:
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
	pc.custom_minimum_size = Vector2(600, 0)
	center.add_child(pc)
	_popup = VBoxContainer.new()
	_popup.add_theme_constant_override("separation", 14)
	pc.add_child(_popup)


## Panel del prototipo: métricas para observar cómo juega cada persona.
## Clasificación: tu puntuación total y, en Android, la tabla global de Google Play Juegos.
func _show_ranking() -> void:
	Sfx.play("tap")
	for c in _popup.get_children():
		c.queue_free()
	var t := Label.new()
	t.text = "Clasificación"
	t.theme_type_variation = "H2"
	_popup.add_child(t)
	var cap := Label.new()
	cap.text = "Tu puntuación total"
	cap.theme_type_variation = "Small"
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_popup.add_child(cap)
	var big := Label.new()
	big.text = UITheme.fmt(Save.total_score())
	big.theme_type_variation = "Logo"
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_popup.add_child(big)
	var info := Label.new()
	info.theme_type_variation = "Small"
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var nl: int = Save.data.scores.size()
	info.text = "Es la suma de tu mejor puntaje en cada nivel (%d nivel%s). Repite niveles para subirla." % [nl, "" if nl == 1 else "es"]
	_popup.add_child(info)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	_popup.add_child(list)
	if Ranking.available():
		if Ranking.signed_in:
			var wait := Label.new()
			wait.text = "Cargando la tabla global…"
			wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			list.add_child(wait)
			var on_top := func(rows: Array):
				if is_instance_valid(list):
					_fill_ranking(list, rows)
			Ranking.top_loaded.connect(on_top, CONNECT_ONE_SHOT)
			Ranking.me_loaded.connect(func(rank: int):
				if is_instance_valid(info) and rank > 0:
					info.text = "Tu posición en el mundo: #%s" % UITheme.fmt(rank), CONNECT_ONE_SHOT)
			Ranking.load_top()
			var all := Button.new()
			all.text = "Ver en Google Play Juegos"
			all.custom_minimum_size = Vector2(0, 86)
			all.pressed.connect(Ranking.show_native)
			_popup.add_child(all)
		else:
			var sign := Button.new()
			sign.text = "Conectar con Google Play Juegos"
			sign.custom_minimum_size = Vector2(0, 86)
			sign.pressed.connect(func():
				Ranking.signed_in_changed.connect(func(_ok): _show_ranking(), CONNECT_ONE_SHOT)
				Ranking.sign_in())
			_popup.add_child(sign)
	else:
		_fill_best_levels(list)
		var note := Label.new()
		note.theme_type_variation = "Small"
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.text = "La tabla global con otros jugadores funciona en el celular con Google Play Juegos."
		_popup.add_child(note)
	var close := Button.new()
	close.text = "Cerrar"
	close.theme_type_variation = "AltButton"
	close.custom_minimum_size = Vector2(0, 86)
	close.pressed.connect(_overlay.hide)
	_popup.add_child(close)
	_overlay.show()


func _rank_row(left: String, right: String, highlight: bool) -> Control:
	var p := PanelContainer.new()
	p.theme_type_variation = "Card" if highlight else "Pill"
	var h := HBoxContainer.new()
	p.add_child(h)
	var a := Label.new()
	a.text = left
	a.theme_type_variation = "H3"
	a.size_flags_horizontal = SIZE_EXPAND_FILL
	a.clip_text = true
	h.add_child(a)
	var b := Label.new()
	b.text = right
	b.theme_type_variation = "H3"
	h.add_child(b)
	return p


func _fill_ranking(list: VBoxContainer, rows: Array) -> void:
	for c in list.get_children():
		c.queue_free()
	if rows.is_empty():
		var l := Label.new()
		l.text = "Todavía no hay puntuaciones. ¡Sé el primero!"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		list.add_child(l)
		return
	for r in rows:
		list.add_child(_rank_row("#%d  %s" % [r.rank, r.name], UITheme.fmt(r.score), r.me))


## En PC (o sin Google Play Juegos): tus 5 mejores niveles.
func _fill_best_levels(list: VBoxContainer) -> void:
	var items := []
	for k in Save.data.scores:
		items.append([int(k), int(Save.data.scores[k])])
	items.sort_custom(func(a, b): return a[1] > b[1])
	if items.is_empty():
		var l := Label.new()
		l.text = "Gana un nivel para sumar puntos."
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		list.add_child(l)
	for it in items.slice(0, 5):
		list.add_child(_rank_row("Nivel %d" % it[0], UITheme.fmt(it[1]), false))


func _show_metrics() -> void:
	for c in _popup.get_children():
		c.queue_free()
	var t := Label.new()
	t.text = "Panel del prototipo"
	t.theme_type_variation = "H2"
	_popup.add_child(t)
	var fails := []
	for k in Save.data.fails:
		fails.append("N%s: %d" % [k, int(Save.data.fails[k])])
	var rows := [
		["Habilidad estimada", "%d%%" % roundi(Save.skill() * 100)],
		["Multiplicador de metas", "×%.2f" % LevelGen.goal_mult(Save.skill())],
		["Niveles ganados", str(int(Save.data.wins))],
		["Anuncios vistos", str(int(Save.data.ads))],
		["Fallos pendientes", ", ".join(fails) if fails.size() > 0 else "ninguno"],
		["Quitar anuncios", "sí" if Save.data.no_ads else "no"],
	]
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	_popup.add_child(grid)
	for r in rows:
		var a := Label.new()
		a.text = r[0]
		a.size_flags_horizontal = SIZE_EXPAND_FILL
		grid.add_child(a)
		var b := Label.new()
		b.text = r[1]
		b.theme_type_variation = "H3"
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(b)
	var lg := Label.new()
	lg.theme_type_variation = "Small"
	var lines := []
	for e in Save.data.log.slice(0, 8):
		lines.append("%s · %s %s" % [e.t, e.e, e.d])
	lg.text = "\n".join(lines) if lines.size() > 0 else "Sin eventos todavía"
	_popup.add_child(lg)
	var reset := Button.new()
	reset.theme_type_variation = "AltButton"
	reset.text = "Reiniciar progreso"
	reset.custom_minimum_size = Vector2(0, 84)
	_reset_armed = false
	reset.pressed.connect(func():
		if not _reset_armed:
			_reset_armed = true
			reset.text = "Toca otra vez para borrar todo"
		else:
			Save.reset()
			_overlay.hide()
			refresh())
	_popup.add_child(reset)
	var close := Button.new()
	close.text = "Cerrar"
	close.custom_minimum_size = Vector2(0, 90)
	close.pressed.connect(_overlay.hide)
	_popup.add_child(close)
	_overlay.show()


func close_overlay() -> bool:
	if _overlay.visible:
		_overlay.hide()
		return true
	return false
