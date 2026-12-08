class_name Skins
## Estilos de arte intercambiables. Cada estilo vive en res://assets/skins/<id>/ con:
##   tile_0..tile_4.svg (flor, sol, gota, hoja, uva), tile_bomb.svg, tile_ray.svg,
##   tile_weed.svg, board_frame.svg (9-patch 240x240) y bg_game.svg (720x1280).
## Para añadir uno nuevo: copia una carpeta, reemplaza los archivos y agrega una entrada aquí.

const LIST := {
	"caramelo": {
		"cost": 0, "name": "Caramelo", "desc": "Brillante y jugoso, con relieve.",
		"title_font": "Fredoka", "body_font": "Nunito",
		"primary": "#34a853", "primary_d": "#1f7a36", "accent": "#ffc233", "accent_d": "#d48a00",
		"panel": "#fff8ec", "panel_rim": "#cdb995", "alt": "#efe3cc", "card": "#ffffff", "card_rim": "#eadcc0",
		"ink": "#2b3a28", "mute": "#6b7a66", "home_bg": "#fff8ec", "logo": "#34a853", "logo_outline": "#ffffff",
		"badge": "#a8693a", "badge_d": "#6e4120", "tip_outline": "#1a5926", "garden_tint": "#ffffff",
		"tiles": ["#ff5a66", "#ffc233", "#4a9cff", "#4cc464", "#a865e6"], "pixel": false,
	},
	"acuarela": {
		"cost": 10, "name": "Acuarela", "desc": "Pastel y hecho a mano, muy relajante.",
		"title_font": "PatrickHand", "body_font": "Nunito",
		"primary": "#7fae8a", "primary_d": "#5b8a66", "accent": "#f4b88a", "accent_d": "#cf8c5c",
		"panel": "#fbf6ee", "panel_rim": "#d8c9b0", "alt": "#efe6d8", "card": "#fffdf8", "card_rim": "#e6dac6",
		"ink": "#4a4038", "mute": "#8a7d70", "home_bg": "#f8f1e5", "logo": "#6f9e7a", "logo_outline": "#fffdf8",
		"badge": "#c99a7a", "badge_d": "#9c7052", "tip_outline": "#8a7d70", "garden_tint": "#fff6ea",
		"tiles": ["#f4a3a8", "#f7d27a", "#9cc7ea", "#a8d5a2", "#c9b0e4"], "pixel": false,
	},
	"plano": {
		"cost": 10, "name": "Plano", "desc": "Moderno, geométrico y de alto contraste.",
		"title_font": "Outfit", "body_font": "Outfit",
		"primary": "#ff5d5d", "primary_d": "#d63c46", "accent": "#ffb800", "accent_d": "#d98e00",
		"panel": "#ffffff", "panel_rim": "#d9d4ca", "alt": "#e9e5dc", "card": "#ffffff", "card_rim": "#e2ddd2",
		"ink": "#22284a", "mute": "#6b6f86", "home_bg": "#f3f0ea", "logo": "#22284a", "logo_outline": "#ffffff",
		"badge": "#22284a", "badge_d": "#151a33", "tip_outline": "#22284a", "garden_tint": "#ffffff",
		"tiles": ["#ff5d5d", "#ffb800", "#3d7bff", "#1fbf75", "#8f5bff"], "pixel": false,
	},
	"pixel": {
		"cost": 12, "name": "Pixel", "desc": "Retro de 16 bits, nostálgico.",
		"title_font": "Jersey10", "body_font": "Jersey10",
		"primary": "#3fa34d", "primary_d": "#1b6a30", "accent": "#f2a516", "accent_d": "#b06a00",
		"panel": "#f4ecd8", "panel_rim": "#1b1420", "alt": "#d9cdb2", "card": "#fffaf0", "card_rim": "#1b1420",
		"ink": "#1b1420", "mute": "#5a4f60", "home_bg": "#e8dcc0", "logo": "#3fa34d", "logo_outline": "#1b1420",
		"badge": "#9c6331", "badge_d": "#1b1420", "tip_outline": "#1b1420", "garden_tint": "#ffffff",
		"tiles": ["#e8464f", "#f2a516", "#2f7de1", "#2fa04a", "#8e48cc"], "pixel": true, "font_scale": 1.25,
	},
	"noche": {
		"cost": 8, "name": "Noche", "desc": "Jardín nocturno con luciérnagas; modo oscuro.",
		"title_font": "Fredoka", "body_font": "Nunito",
		"primary": "#3fbf7f", "primary_d": "#23885a", "accent": "#ffd166", "accent_d": "#c9952e",
		"panel": "#1f2747", "panel_rim": "#0b1028", "alt": "#2c3560", "card": "#232c52", "card_rim": "#121833",
		"ink": "#eef1ff", "mute": "#a8b0d8", "home_bg": "#141a33", "logo": "#ffd166", "logo_outline": "#141a33",
		"badge": "#3a2a22", "badge_d": "#05070f", "tip_outline": "#05070f", "garden_tint": "#7480c4",
		"tiles": ["#ff6b8a", "#ffd166", "#5ec8ff", "#6ee7a0", "#c49bff"], "pixel": false,
	},
}

## Orden en la tienda (de menor a mayor costo). "cost" = estrellas para desbloquearlo; 0 = gratis.
const ORDER := ["caramelo", "noche", "acuarela", "plano", "pixel"]


static func current_id() -> String:
	var id := str(Save.data.get("skin", "caramelo"))
	return id if LIST.has(id) and owns(id) else "caramelo"


static func cost(id: String) -> int:
	return int(LIST[id].get("cost", 0))


static func owns(id: String) -> bool:
	return cost(id) == 0 or Save.data.get("skins", []).has(id)


## Gasta estrellas y desbloquea el estilo. Devuelve false si no alcanzan.
static func unlock(id: String) -> bool:
	if owns(id):
		return true
	if Save.stars() < cost(id):
		return false
	Save.data.stars = Save.stars() - cost(id)
	Save.data.skins.append(id)
	Save.log_event("estilo desbloqueado", id)
	Save.save()
	return true


static func cur() -> Dictionary:
	return LIST[current_id()]


static func col(key: String) -> Color:
	return Color(cur()[key])


## Ruta de un archivo del estilo. Si el estilo no lo trae, usa el de Caramelo.
static func file(name: String, id: String = "") -> String:
	var p := "res://assets/skins/%s/%s" % [id if id != "" else current_id(), name]
	return p if ResourceLoader.exists(p) else "res://assets/skins/caramelo/" + name


static func tile(k: int, id: String = "") -> Texture2D:
	var n := "tile_%d.svg" % k
	if k == 10: n = "tile_bomb.svg"
	elif k == 11: n = "tile_ray.svg"
	elif k == 20: n = "tile_weed.svg"
	elif k == 21: n = "tile_stone.svg"
	elif k == 22: n = "tile_stone_cracked.svg"
	return load(file(n, id))
