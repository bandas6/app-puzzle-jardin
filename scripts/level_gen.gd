class_name LevelGen
## Genera los niveles (infinitos) y aplica la dificultad adaptativa.
## Los niveles se agrupan en capítulos de 15. Cada capítulo sube un poco la dificultad
## y algunos traen algo nuevo. Dentro del capítulo la curva es de "sierra": los niveles
## 5, 10 y 15 son difíciles y el siguiente es un respiro.

const WEED := 20
const STONE := 21
const PER_CHAPTER := 15

const CHAPTERS := [
	{"name": "El jardín", "new": "Toca grupos de 2 o más fichas iguales."},
	{"name": "El estanque", "new": "Nuevo: piedras. Rómpelas con 2 jugadas al lado."},
	{"name": "El huerto", "new": "Más piedras y maleza, y metas más grandes."},
	{"name": "El bosque", "new": "Menos movimientos: aprovecha bombas y rayos."},
	{"name": "La colina", "new": "Tableros llenos de obstáculos."},
	{"name": "El invernadero", "new": "El reto final… y luego, temporadas sin fin."},
]


static func chapter_of(n: int) -> int:
	return floori((n - 1) / float(PER_CHAPTER))


static func chapter_name(c: int) -> String:
	if c < CHAPTERS.size():
		return CHAPTERS[c].name
	return "Temporada %d" % (c - CHAPTERS.size() + 2)


static func chapter_intro(c: int) -> String:
	return CHAPTERS[c].new if c < CHAPTERS.size() else "Niveles cada vez más difíciles."


## Posición dentro del capítulo: 1..15.
static func pos_in_chapter(n: int) -> int:
	return (n - 1) % PER_CHAPTER + 1


static func is_hard(n: int) -> bool:
	return n > 4 and pos_in_chapter(n) % 5 == 0


static func goal_mult(skill: float) -> float:
	return clampf(1.0 + (skill - 0.3) * 0.6, 0.85, 1.2)


static func make(n: int, skill: float, fails: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 97 + 13
	var ch := chapter_of(n)
	var p := pos_in_chapter(n)
	var hard := is_hard(n)
	var easy := n > 15 and (p == 1 or p == 6 or p == 11)
	var colors := 4 if n < 6 else 5
	var stones := 0
	var weeds := 0
	if n >= 5:
		var obst := mini(14, 3 + floori(n / 2.0))
		if n >= 16:
			stones = mini(8, 2 + floori((n - 16) / 4.0))
		weeds = maxi(0, obst - stones)
		if ch >= 4:
			weeds = mini(weeds + 2, 14)
	if easy:
		weeds = floori(weeds * 0.7)
		stones = floori(stones * 0.6)
	var ng := 1 if n < 4 else (2 if n < 9 else 3)
	if stones > 0 and weeds > 0:
		ng = mini(ng, 2)  # máximo 4 metas en pantalla
	var m := goal_mult(skill) * (1.1 if hard else (0.85 if easy else 1.0))
	var bonus := mini(6, fails * 2)
	var pool := []
	for i in colors:
		pool.append(i)
	var need_base := 6.0 + 1.3 * mini(n, 15) + 0.3 * maxi(0, n - 15)
	var goals := []
	for i in ng:
		var k: int = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		goals.append({"k": k, "need": int(round(minf(38.0, need_base) * m)), "got": 0})
	var base := 20 + (ng - 1) * 4 - mini(5, floori(n / 4.0))
	if ch >= 3:
		base -= 1
	if weeds > 0:
		goals.append({"k": WEED, "need": weeds, "got": 0})
		base += 3
	if stones > 0:
		goals.append({"k": STONE, "need": stones, "got": 0})
		base += 2 + ceili(stones / 2.0)
	if hard:
		base += 2  # metas un 10 % más grandes, pero con un poco más de margen
	return {"n": n, "colors": colors, "goals": goals, "weeds": weeds, "stones": stones,
		"base": base, "bonus": bonus, "moves": base + bonus, "mult": m,
		"chapter": ch, "pos": p, "hard": hard}
