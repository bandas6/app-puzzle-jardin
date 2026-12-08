extends Node
## Progreso del jugador, guardado en user://brotes_save.json

const PATH := "user://brotes_save.json"
var data: Dictionary = {}


func _ready() -> void:
	load_data()


func fresh() -> Dictionary:
	return {
		"v": 1, "lvl": 1, "stars": 0, "owned": [], "fails": {}, "best": {},
		"skill": 0.3, "wins": 0, "ads": 0, "no_ads": false, "sound": true, "skin": "caramelo", "skins": [], "scores": {}, "zone_seen": 0, "log": [],
	}


func load_data() -> void:
	data = fresh()
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		var parsed = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			for k in parsed:
				data[k] = parsed[k]


func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


func reset() -> void:
	data = fresh()
	save()


func level() -> int:
	return int(data.lvl)


func stars() -> int:
	return int(data.stars)


func skill() -> float:
	return float(data.skill)


func get_fails(n: int) -> int:
	return int(data.fails.get(str(n), 0))


func record_fail(n: int) -> void:
	data.fails[str(n)] = get_fails(n) + 1
	data.skill = snappedf(skill() * 0.85, 0.001)
	save()


func record_win(n: int, st: int, ratio: float) -> void:
	data.stars = stars() + st
	data.best[str(n)] = maxi(int(data.best.get(str(n), 0)), st)
	data.skill = snappedf(skill() * 0.7 + minf(1.0, ratio) * 0.3, 0.001)
	data.lvl = maxi(level(), n + 1)
	data.wins = int(data.wins) + 1
	data.fails.erase(str(n))
	save()


## Guarda los puntos de un nivel ganado. Devuelve true si es un récord nuevo.
func record_score(n: int, pts: int) -> bool:
	var prev := int(data.scores.get(str(n), 0))
	if pts <= prev:
		return false
	data.scores[str(n)] = pts
	save()
	return true


func best_score(n: int) -> int:
	return int(data.scores.get(str(n), 0))


## Puntuación total: la suma del mejor puntaje de cada nivel. Es la que va a la clasificación.
func total_score() -> int:
	var t := 0
	for k in data.scores:
		t += int(data.scores[k])
	return t


func owns(id: String) -> bool:
	return data.owned.has(id)


func buy_deco(id: String, cost: int) -> bool:
	if owns(id) or stars() < cost:
		return false
	data.stars = stars() - cost
	data.owned.append(id)
	save()
	return true


## Registro de eventos (en la versión real, enviarlos a tu herramienta de analítica).
func log_event(e: String, d: String = "") -> void:
	var t := Time.get_time_string_from_system().substr(0, 5)
	data.log.push_front({"t": t, "e": e, "d": d})
	if data.log.size() > 12:
		data.log.resize(12)
	save()
	print("[evento] ", e, " ", d)
