extends Control
## Raíz del juego: crea el tema, las dos pantallas y maneja el botón atrás.

const Home := preload("res://scripts/home.gd")
const Game := preload("res://scripts/game.gd")

var home: Home
var game: Game


var _toast: Label


func _ready() -> void:
	_build()
	Monetization.notice.connect(toast)
	if "--autoplay" in OS.get_cmdline_user_args():
		var ap = load("res://tests/autoplay.gd").new()
		ap.main = self
		add_child(ap)


## Construye las pantallas con el estilo de arte actual (se llama de nuevo al cambiarlo).
func _build() -> void:
	if home:
		home.queue_free()
		game.queue_free()
	theme = UITheme.make()
	var safe := _safe_top()
	home = Home.new()
	home.safe_top = safe
	add_child(home)
	game = Game.new()
	game.safe_top = safe
	add_child(game)
	game.hide()
	home.play_pressed.connect(_on_play)
	home.skin_changed.connect(_build)
	game.exit_requested.connect(_on_exit)


func toast(text: String) -> void:
	if _toast:
		_toast.queue_free()
	_toast = Label.new()
	_toast.text = text
	_toast.theme_type_variation = "Ribbon"
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.size = Vector2(size.x - 80, 0)
	_toast.position = Vector2(40, size.y * 0.12)
	add_child(_toast)
	var l := _toast
	var tw := create_tween()
	tw.tween_interval(2.4)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)


func _safe_top() -> float:
	if not OS.has_feature("mobile"):
		return 0.0
	var safe := DisplayServer.get_display_safe_area()
	var screen := DisplayServer.screen_get_size()
	if screen.y <= 0:
		return 0.0
	return safe.position.y * get_viewport_rect().size.y / float(screen.y)


func _on_play() -> void:
	home.hide()
	game.show()
	game.start_level(Save.level())


func _on_exit() -> void:
	game.hide()
	home.show()
	home.refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if game.visible:
			game.request_back()
		elif not home.close_overlay():
			get_tree().quit()
