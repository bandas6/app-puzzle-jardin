extends Control
## Tablero de Brotes: toca grupos de 2 o más fichas iguales.
## 5 o más crean una bomba (3x3); 7 o más crean un rayo (fila + columna).

signal move_made(counts: Dictionary, group_size: int, special_made: int, at: Vector2)
signal settled
signal shuffled

const W := 7
const H := 8
const BOMB := 10
const RAY := 11
const WEED := 20
const STONE := 21  ## piedra: el primer golpe la raja
const CRACKED := 22  ## piedra rajada: el segundo golpe la rompe

var grid: Array = []
var n_colors := 4
var cell := 96.0
var busy := false
var locked := true
var _idle := 0.0
var _hint: Array = []
var _hint_tw: Tween
var _shake_tw: Tween
var _tex := {}
var _colors: Array[Color] = []
var _spark: Texture2D
var _leaf: Texture2D
var _cell_a := StyleBoxFlat.new()
var _cell_b := StyleBoxFlat.new()


func _ready() -> void:
	for k in [0, 1, 2, 3, 4, BOMB, RAY, WEED, STONE, CRACKED]:
		_tex[k] = Skins.tile(k)
	var pal: Array = Skins.cur().tiles
	for i in 5:
		_colors.append(Color(pal[i]))
	if Skins.cur().pixel:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_spark = load("res://assets/fx/spark.svg")
	_leaf = load("res://assets/fx/leaf.svg")
	for sb in [_cell_a, _cell_b]:
		sb.set_corner_radius_all(16)
		sb.anti_aliasing = true
	_cell_a.bg_color = Color(1, 1, 1, 0.08)
	_cell_b.bg_color = Color(0, 0, 0, 0.1)
	clip_contents = true
	mouse_filter = MOUSE_FILTER_STOP
	resized.connect(_relayout)


static func is_color(k: int) -> bool:
	return k >= 0 and k < 5


static func is_obstacle(k: int) -> bool:
	return k == WEED or k == STONE or k == CRACKED


static func is_special(k: int) -> bool:
	return k == BOMB or k == RAY


func _row(i: int) -> int:
	return floori(float(i) / W)


func _pos(i: int) -> Vector2:
	return Vector2((i % W + 0.5) * cell, (_row(i) + 0.5) * cell)


func _nb(i: int) -> Array:
	var r := _row(i)
	var c := i % W
	var o := []
	if r > 0: o.append(i - W)
	if r < H - 1: o.append(i + W)
	if c > 0: o.append(i - 1)
	if c < W - 1: o.append(i + 1)
	return o


func new_level(colors: int, weeds: int, stones: int = 0) -> void:
	_stop_hint()
	locked = true
	busy = true
	n_colors = colors
	for t in grid:
		if t != null:
			t.s.queue_free()
	grid.clear()
	grid.resize(W * H)
	var kinds := []
	while true:
		kinds.clear()
		for i in W * H:
			kinds.append(randi() % n_colors)
		var spots := range(W, W * H)
		spots.shuffle()
		for j in mini(weeds, spots.size()):
			kinds[spots[j]] = WEED
		for j in range(weeds, mini(weeds + stones, spots.size())):
			kinds[spots[j]] = STONE
		if _has_moves_k(kinds):
			break
	for i in W * H:
		var t := _make(kinds[i])
		grid[i] = t
		t.s.position = _pos(i) - Vector2(0, (H + 1) * cell)
		_fall(t, i, H + 1, (H - _row(i)) * 0.04 + (i % W) * 0.015)
	await get_tree().create_timer(0.95).timeout
	busy = false
	locked = false


func _make(k: int) -> Dictionary:
	var s := Sprite2D.new()
	s.texture = _tex[k]
	add_child(s)
	var t := {"k": k, "s": s, "tw": null}
	_fit(t)
	return t


func _fit(t: Dictionary) -> void:
	var sc: float = cell * 0.96 / float(t.s.texture.get_width())
	t.base = Vector2(sc, sc)
	t.s.scale = t.base


func _relayout() -> void:
	cell = size.x / W
	for i in grid.size():
		var t = grid[i]
		if t != null:
			if t.tw:
				t.tw.kill()
			_fit(t)
			t.s.position = _pos(i)
	queue_redraw()


func _draw() -> void:
	for i in W * H:
		var r := _row(i)
		var c := i % W
		var rect := Rect2(c * cell + 3, r * cell + 3, cell - 6, cell - 6)
		draw_style_box(_cell_a if (r + c) % 2 == 0 else _cell_b, rect)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var c := int(e.position.x / cell)
		var r := int(e.position.y / cell)
		if c >= 0 and c < W and r >= 0 and r < H:
			tap(r * W + c)
		accept_event()


func tap(i: int) -> void:
	if busy or locked or grid[i] == null:
		return
	_idle = 0.0
	_stop_hint()
	var k: int = grid[i].k
	var hit := {}
	var spawn := -1
	if is_color(k):
		var g := _group(i)
		if g.size() < 2:
			_shake(grid[i])
			Sfx.play("nope")
			return
		for j in g:
			hit[j] = true
			for m in _nb(j):
				if is_obstacle(grid[m].k):
					hit[m] = true
		if g.size() >= 7:
			spawn = RAY
		elif g.size() >= 5:
			spawn = BOMB
	elif is_special(k):
		hit[i] = true
	else:
		_shake(grid[i])
		Sfx.play("nope")
		return
	var had_special := _expand(hit)
	var counts := {}
	var cracks := []
	for j in hit.keys():
		var kk: int = grid[j].k
		if kk == STONE:
			cracks.append(j)  # se raja pero no se va
			hit.erase(j)
			continue
		if kk == CRACKED:
			kk = STONE
		counts[kk] = counts.get(kk, 0) + 1
	busy = true
	var origin := _pos(i)
	move_made.emit(counts, hit.size(), spawn, origin)
	if had_special:
		Sfx.play("boom")
		_shake_board()
		Input.vibrate_handheld(60)
	else:
		Sfx.play("pop" if hit.size() < 5 else "pop2", 1.0 + minf(hit.size(), 12) * 0.03)
		Input.vibrate_handheld(20)
	for j in hit:
		var delay := _pos(j).distance_to(origin) / cell * 0.03
		_pop(grid[j], delay)
		grid[j] = null
	for j in cracks:
		_crack(grid[j])
	if spawn != -1:
		var sp := _make(spawn)
		grid[i] = sp
		sp.s.position = origin
		sp.s.scale = Vector2.ZERO
		var tw := create_tween()
		tw.tween_interval(0.12)
		tw.tween_property(sp.s, "scale", sp.base * 1.3, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(sp.s, "scale", sp.base, 0.1)
	await get_tree().create_timer(0.24).timeout
	var max_d := _collapse()
	await get_tree().create_timer(0.2 + 0.05 * max_d).timeout
	if not _has_moves():
		await _shuffle()
	busy = false
	settled.emit()


func _group(i: int) -> Array:
	var k: int = grid[i].k
	var seen := {i: true}
	var st := [i]
	while st.size() > 0:
		var j: int = st.pop_back()
		for m in _nb(j):
			if not seen.has(m) and grid[m] != null and grid[m].k == k:
				seen[m] = true
				st.append(m)
	return seen.keys()


func _area(i: int, k: int) -> Array:
	var r := _row(i)
	var c := i % W
	var o := []
	if k == BOMB:
		for a in range(-1, 2):
			for b in range(-1, 2):
				var y := r + a
				var x := c + b
				if y >= 0 and y < H and x >= 0 and x < W:
					o.append(y * W + x)
	else:
		for x in W:
			o.append(r * W + x)
		for y in H:
			o.append(y * W + c)
	return o


func _expand(hit: Dictionary) -> bool:
	var q: Array = hit.keys()
	var any := false
	while q.size() > 0:
		var j: int = q.pop_back()
		var t = grid[j]
		if t != null and is_special(t.k):
			any = true
			for m in _area(j, t.k):
				if not hit.has(m):
					hit[m] = true
					q.append(m)
	return any


func _crack(t: Dictionary) -> void:
	t.k = CRACKED
	t.s.texture = _tex[CRACKED]
	_shake(t)
	_burst(t.s.position, Color("#9aa0ad"), false)


func _color_of(k: int) -> Color:
	if is_color(k):
		return _colors[k]
	if k == WEED:
		return Color("#7cc04f")
	if k == CRACKED or k == STONE:
		return Color("#9aa0ad")
	return Color("#ffd84d")


func _pop(t: Dictionary, delay: float) -> void:
	var s: Sprite2D = t.s
	if t.tw:
		t.tw.kill()
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_property(s, "scale", t.base * 1.22, 0.06)
	tw.tween_property(s, "scale", Vector2.ZERO, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(s, "modulate:a", 0.0, 0.13)
	tw.tween_callback(s.queue_free)
	get_tree().create_timer(delay + 0.06).timeout.connect(_burst.bind(s.position, _color_of(t.k), t.k == WEED))


func _burst(at: Vector2, col: Color, leaf: bool) -> void:
	var p := CPUParticles2D.new()
	p.texture = _leaf if leaf else _spark
	p.position = at
	p.one_shot = true
	p.amount = 7
	p.explosiveness = 1.0
	p.lifetime = 0.6
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = 140.0
	p.initial_velocity_max = 320.0
	p.gravity = Vector2(0, 800)
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = 0.35 * cell / 96.0
	p.scale_amount_max = 0.8 * cell / 96.0
	p.color = col
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = g
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)


## Hace caer las fichas y rellena los huecos. Devuelve la mayor distancia de caída.
func _collapse() -> int:
	var max_d := 0
	for c in W:
		var r := H - 1
		for y in range(H - 1, -1, -1):
			var t = grid[y * W + c]
			if t != null:
				if r != y:
					grid[r * W + c] = t
					grid[y * W + c] = null
					_fall(t, r * W + c, r - y, 0.0)
					max_d = maxi(max_d, r - y)
				r -= 1
		var e := r + 1
		for y in range(r, -1, -1):
			var t := _make(randi() % n_colors)
			grid[y * W + c] = t
			t.s.position = _pos(y * W + c) - Vector2(0, (e + 0.3) * cell)
			_fall(t, y * W + c, e, (r - y) * 0.03)
			max_d = maxi(max_d, e)
	return max_d


func _fall(t: Dictionary, i: int, d: int, delay: float) -> void:
	var s: Sprite2D = t.s
	if t.tw:
		t.tw.kill()
	var tw := create_tween()
	t.tw = tw
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(s, "position", _pos(i), 0.14 + 0.045 * d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(s, "scale", Vector2(t.base.x * 1.1, t.base.y * 0.88), 0.06)
	tw.tween_property(s, "scale", t.base, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _has_moves_k(kinds: Array) -> bool:
	for i in W * H:
		var k: int = kinds[i]
		if is_special(k):
			return true
		if is_color(k):
			for m in _nb(i):
				if kinds[m] == k:
					return true
	return false


func _has_moves() -> bool:
	var kinds := []
	for t in grid:
		kinds.append(t.k if t != null else -1)
	return _has_moves_k(kinds)


func _shuffle() -> void:
	shuffled.emit()
	var idx := []
	var ks := []
	for i in W * H:
		if is_color(grid[i].k):
			idx.append(i)
			ks.append(grid[i].k)
	var ok := false
	for attempt in 40:
		ks.shuffle()
		for n in idx.size():
			grid[idx[n]].k = ks[n]
		if _has_moves():
			ok = true
			break
	while not ok:
		for n in idx.size():
			grid[idx[n]].k = randi() % n_colors
		ok = _has_moves()
	for n in idx.size():
		var t: Dictionary = grid[idx[n]]
		var tw := create_tween()
		tw.tween_property(t.s, "scale", Vector2.ZERO, 0.15)
		tw.tween_callback(func(): t.s.texture = _tex[t.k])
		tw.tween_property(t.s, "scale", t.base, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.45).timeout


func _shake(t: Dictionary) -> void:
	var s: Sprite2D = t.s
	var p0: Vector2 = s.position
	var tw := create_tween()
	for dx in [-8.0, 8.0, -5.0, 0.0]:
		tw.tween_property(s, "position", p0 + Vector2(dx, 0), 0.05)


func _shake_board() -> void:
	if _shake_tw and _shake_tw.is_running():
		return
	var p0 := position
	_shake_tw = create_tween()
	for d in [Vector2(9, 3), Vector2(-7, -4), Vector2(5, 2), Vector2.ZERO]:
		_shake_tw.tween_property(self, "position", p0 + d, 0.045)


func _process(delta: float) -> void:
	if busy or locked:
		return
	_idle += delta
	if _idle > 5.0 and _hint.is_empty():
		_show_hint()


## Pista: después de 5 s sin jugar, el grupo más grande late suavemente.
func _show_hint() -> void:
	var best := []
	for i in W * H:
		if grid[i] != null and is_color(grid[i].k):
			var g := _group(i)
			if g.size() > best.size():
				best = g
	if best.size() < 2:
		return
	_hint = best
	_hint_tw = create_tween().set_loops()
	for n in best.size():
		var t: Dictionary = grid[best[n]]
		var step := _hint_tw.tween_property(t.s, "scale", t.base * 1.12, 0.35) if n == 0 else _hint_tw.parallel().tween_property(t.s, "scale", t.base * 1.12, 0.35)
		step.set_trans(Tween.TRANS_SINE)
	for n in best.size():
		var t: Dictionary = grid[best[n]]
		var step := _hint_tw.tween_property(t.s, "scale", t.base, 0.35) if n == 0 else _hint_tw.parallel().tween_property(t.s, "scale", t.base, 0.35)
		step.set_trans(Tween.TRANS_SINE)


func _stop_hint() -> void:
	_idle = 0.0
	if _hint_tw:
		_hint_tw.kill()
		_hint_tw = null
	for j in _hint:
		if j < grid.size() and grid[j] != null:
			grid[j].s.scale = grid[j].base
	_hint.clear()


func lock() -> void:
	locked = true
	_stop_hint()
