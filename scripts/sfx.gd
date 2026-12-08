extends Node
## Efectos de sonido sencillos (generados para el prototipo).

var _streams := {}
var _players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	for n in ["pop", "pop2", "nope", "boom", "win", "lose", "coin", "tap"]:
		_streams[n] = load("res://assets/sfx/%s.wav" % n)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play(n: String, pitch: float = 1.0) -> void:
	if not Save.data.get("sound", true) or not _streams.has(n):
		return
	for p in _players:
		if not p.playing:
			p.stream = _streams[n]
			p.pitch_scale = pitch
			p.play()
			return
