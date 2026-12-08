class_name UITheme
## Tema visual: botones gruesos con relieve, paneles crema y tipografías Fredoka + Nunito.


static var current: Theme
static var fredoka: FontVariation
static var nunito: FontVariation
static var fscale := 1.0


## 12345 → "12.345"
static func fmt(v: int) -> String:
	var s := str(absi(v))
	var o := ""
	while s.length() > 3:
		o = "." + s.right(3) + o
		s = s.left(s.length() - 3)
	return ("-" if v < 0 else "") + s + o


static func font(path: String, wght: int) -> FontVariation:
	var fv := FontVariation.new()
	fv.base_font = load(path)
	var ts := TextServerManager.get_primary_interface()
	if path.contains("Jersey"):
		# Fuente pixel: peso normal, sin ligaduras ni suavizado (si no, deforma letras como "C" o "fl").
		fv.variation_opentype = {ts.name_to_tag("wght"): 500}
		fv.opentype_features = {ts.name_to_tag("liga"): 0, ts.name_to_tag("calt"): 0}
		var base: FontFile = fv.base_font
		base.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		base.hinting = TextServer.HINTING_NONE
		base.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	else:
		fv.variation_opentype = {ts.name_to_tag("wght"): wght}
	return fv


static func box(bg: Color, radius: int = 28, rim: Color = Color.TRANSPARENT, rim_w: int = 0, shadow: int = 0, pad: int = 24) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.anti_aliasing = true
	if rim_w > 0:
		s.border_width_bottom = rim_w
		s.border_color = rim
	if shadow > 0:
		s.shadow_size = shadow
		s.shadow_color = Color(0.1, 0.2, 0.05, 0.22)
		s.shadow_offset = Vector2(0, shadow * 0.5)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	return s


static func _button(th: Theme, name: String, bg: Color, rim: Color, fg: Color, size: int, radius: int = 28) -> void:
	if name != "Button":
		th.set_type_variation(name, "Button")
	var n := box(bg, radius, rim, 9)
	var h := box(bg.lightened(0.08), radius, rim, 9)
	var p := box(bg.darkened(0.04), radius, rim, 3)
	p.content_margin_top = 20
	var d := box(Color("#b9b3a6"), radius, Color("#948d7e"), 9)
	th.set_stylebox("normal", name, n)
	th.set_stylebox("hover", name, h)
	th.set_stylebox("pressed", name, p)
	th.set_stylebox("disabled", name, d)
	th.set_stylebox("focus", name, StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		th.set_color(c, name, fg)
	th.set_color("font_disabled_color", name, Color(1, 1, 1, 0.85))
	th.set_font("font", name, fredoka)
	th.set_font_size("font_size", name, int(size * fscale))
	th.set_constant("icon_max_width", name, 40)
	th.set_constant("h_separation", name, 10)


static func _label(th: Theme, name: String, f: Font, size: int, col: Color, outline: int = 0, outline_col: Color = Color.WHITE) -> void:
	th.set_type_variation(name, "Label")
	th.set_font("font", name, f)
	th.set_font_size("font_size", name, int(size * fscale))
	th.set_color("font_color", name, col)
	if outline > 0:
		th.set_constant("outline_size", name, outline)
		th.set_color("font_outline_color", name, outline_col)


static func _panel(th: Theme, name: String, sb: StyleBox) -> void:
	if name != "PanelContainer":
		th.set_type_variation(name, "PanelContainer")
	th.set_stylebox("panel", name, sb)


static func make() -> Theme:
	var k := Skins.cur()
	fscale = float(k.get("font_scale", 1.0))
	var GREEN := Color(k.primary)
	var GREEN_D := Color(k.primary_d)
	var SUN := Color(k.accent)
	var SUN_D := Color(k.accent_d)
	var CREAM := Color(k.panel)
	var SAND := Color(k.alt)
	var SAND_D := Color(k.panel_rim)
	var INK := Color(k.ink)
	var MUTE := Color(k.mute)
	var WOOD := Color(k.badge)
	var WOOD_D := Color(k.badge_d)
	fredoka = font("res://assets/fonts/%s.ttf" % k.title_font, 600)
	nunito = font("res://assets/fonts/%s.ttf" % k.body_font, 600)
	var th := Theme.new()
	th.default_font = nunito
	th.default_font_size = int(28 * fscale)
	th.set_color("font_color", "Label", INK)
	_button(th, "Button", GREEN, GREEN_D, Color.WHITE, 34)
	_button(th, "BigButton", GREEN, GREEN_D, Color.WHITE, 46, 34)
	_button(th, "SunButton", SUN, SUN_D, Color("#4a3300"), 34)
	_button(th, "AltButton", SAND, SAND_D.darkened(0.05), INK, 32)
	_button(th, "IconButton", GREEN, GREEN_D, Color.WHITE, 28, 26)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb: StyleBoxFlat = th.get_stylebox(st, "IconButton").duplicate()
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		th.set_stylebox(st, "IconButton", sb)
	th.set_constant("icon_max_width", "IconButton", 44)
	_label(th, "Logo", fredoka, 68, Color(k.logo), 14, Color(k.logo_outline))
	th.set_color("font_shadow_color", "Logo", Color(0.1, 0.35, 0.15, 0.35))
	th.set_constant("shadow_offset_y", "Logo", 5)
	_label(th, "H2", fredoka, 42, INK)
	_label(th, "H3", fredoka, 30, INK)
	_label(th, "Small", nunito, 22, MUTE)
	_label(th, "Assist", fredoka, 24, GREEN.lightened(0.1) if INK.v > 0.5 else GREEN_D, 8, CREAM)
	_label(th, "Moves", fredoka, 60, Color.WHITE, 8, WOOD_D)
	_label(th, "MovesSmall", fredoka, 22, Color("#ffe9cc"))
	_label(th, "Goal", fredoka, 36, INK)
	_label(th, "Float", fredoka, 64, Color.WHITE, 16, Color("#e0702a"))
	_label(th, "Ribbon", fredoka, 40, Color.WHITE, 10, GREEN_D)
	_panel(th, "PanelContainer", box(CREAM, 40, SAND_D, 8, 20, 36))
	var card := box(Color(k.card), 28, Color(k.card_rim), 6, 0, 18)
	card.border_width_left = 2
	card.border_width_right = 2
	card.border_width_top = 2
	_panel(th, "Card", card)
	_panel(th, "Wood", box(WOOD, 28, WOOD_D, 8, 10, 18))
	var pill_bg := CREAM
	pill_bg.a = 0.9
	_panel(th, "Pill", box(pill_bg, 40, SAND_D, 5, 0, 18))
	var goals_bg := CREAM
	goals_bg.a = 0.95
	_panel(th, "Goals", box(goals_bg, 32, SAND_D, 6, 12, 20))
	var bg := box(SAND, 12)
	var fill := box(SUN, 12)
	th.set_stylebox("background", "ProgressBar", bg)
	th.set_stylebox("fill", "ProgressBar", fill)
	current = th
	return th
