extends Node
## Clasificación global con Google Play Juegos (autoload Ranking).
## En Android usa el plugin GodotPlayGameServices; en PC solo muestra tu puntuación.

signal top_loaded(rows: Array)   ## [{rank, name, score, me}]
signal me_loaded(rank: int)      ## tu posición (0 = sin datos)
signal signed_in_changed(ok: bool)

var native := false
var signed_in := false
var _sign: Node
var _boards: Node
var _players: Node
var _me_id := ""
var _pending_show := false


func _ready() -> void:
	# Sin ID de tabla configurado no se inicia Play Juegos (ver MONETIZACION.md).
	native = Engine.has_singleton("GodotPlayGameServices") and AdsConfig.LEADERBOARD_TOTAL != ""
	if not native:
		return
	var gpgs := get_node_or_null("/root/GodotPlayGameServices")
	if gpgs == null or gpgs.initialize() != 0:
		native = false
		return
	_sign = load("res://addons/GodotPlayGameServices/scripts/sign_in/sign_in_client.gd").new()
	_boards = load("res://addons/GodotPlayGameServices/scripts/leaderboards/leaderboards_client.gd").new()
	_players = load("res://addons/GodotPlayGameServices/scripts/players/players_client.gd").new()
	add_child(_sign)
	add_child(_boards)
	add_child(_players)
	_players.current_player_loaded.connect(func(p):
		if p:
			_me_id = p.player_id)
	_sign.user_authenticated.connect(_on_auth)
	_boards.top_scores_loaded.connect(_on_top)
	_boards.score_loaded.connect(func(_id, score):
		me_loaded.emit(score.rank if score else 0))
	_sign.is_authenticated()


func available() -> bool:
	return native and AdsConfig.LEADERBOARD_TOTAL != ""


func _on_auth(ok: bool) -> void:
	signed_in = ok
	signed_in_changed.emit(ok)
	if ok:
		_players.load_current_player(false)
		submit(Save.total_score())
		if _pending_show:
			_pending_show = false
			show_native()


## Sube la puntuación total. Google guarda solo la mejor, así que se puede llamar siempre.
func submit(total: int) -> void:
	if available() and signed_in and total > 0:
		_boards.submit_score(AdsConfig.LEADERBOARD_TOTAL, total)


func sign_in() -> void:
	if native:
		_sign.sign_in()


## Abre la pantalla de clasificación de Google Play Juegos.
func show_native() -> void:
	if not available():
		return
	if not signed_in:
		_pending_show = true
		sign_in()
		return
	_boards.show_leaderboard(AdsConfig.LEADERBOARD_TOTAL)


## Pide los 10 mejores y tu posición. Responde con top_loaded y me_loaded.
func load_top() -> void:
	if not (available() and signed_in):
		top_loaded.emit([])
		return
	_boards.load_top_scores(AdsConfig.LEADERBOARD_TOTAL, 2, 0, 10, true)  # todos los tiempos, pública
	_boards.load_player_score(AdsConfig.LEADERBOARD_TOTAL, 2, 0)


func _on_top(_id: String, scores) -> void:
	var rows := []
	if scores:
		for sc in scores.scores:
			rows.append({"rank": sc.rank, "name": sc.score_holder_display_name, "score": sc.raw_score,
				"me": sc.score_holder != null and _me_id != "" and sc.score_holder.player_id == _me_id})
	top_loaded.emit(rows)

