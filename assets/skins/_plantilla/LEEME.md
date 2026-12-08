# Cómo añadir o cambiar un estilo de arte

Cada estilo es una carpeta en `assets/skins/<id>/`. El juego carga estos archivos por nombre:

| Archivo | Tamaño | Qué es |
|---|---|---|
| `tile_0.svg` … `tile_4.svg` | 192×192 | Fichas: flor, sol, gota, hoja, uva (en ese orden) |
| `tile_bomb.svg` | 192×192 | Ficha especial bomba (grupo de 5) |
| `tile_ray.svg` | 192×192 | Ficha especial rayo (grupo de 7) |
| `tile_weed.svg` | 192×192 | Maleza (obstáculo) |
| `tile_stone.svg`, `tile_stone_cracked.svg` | 192×192 | Piedra y piedra rajada (obstáculo de 2 golpes) |
| `board_frame.svg` | 240×240 | Marco del tablero, se estira como *9-patch*: deja 50 px de borde a los lados y arriba, 58 abajo |
| `bg_game.svg` | 720×1280 | Fondo de la pantalla de juego |

Si a un estilo le falta un archivo, el juego usa el de Caramelo. Pueden ser `.svg` o `.png` (si usas PNG, cambia la extensión en `Skins.file`/`Skins.tile`). Usa PNG de 256×256 para fichas si vienen de un artista o un pack.

## Pasos

1. Copia la carpeta de un estilo parecido (por ejemplo `caramelo`) con otro nombre, como `mi_estilo`.
2. Reemplaza los archivos por los nuevos, con los mismos nombres.
3. En `scripts/skins.gd`, copia una entrada de `LIST` con la clave `"mi_estilo"` y ajusta:
   - `cost`: estrellas para desbloquearlo (0 = gratis desde el inicio). Como referencia, las 8 decoraciones del jardín cuestan 30 estrellas en total y cada nivel da de 1 a 3.
   - `name` y `desc`: lo que ve el jugador en la tienda y en *Ajustes*.
   - `title_font` y `body_font`: nombre del `.ttf` en `assets/fonts/`.
   - Colores de botones (`primary`, `accent`), paneles (`panel`, `card`), texto (`ink`, `mute`) y fondo del inicio (`home_bg`).
   - `tiles`: color de cada ficha, para las partículas.
   - `garden_tint`: tiñe el jardín (blanco = sin cambio).
   - `pixel: true` si el arte es pixel art (desactiva el suavizado).
4. Agrega `"mi_estilo"` a `ORDER` para que aparezca en la tienda y en *Ajustes* (en ese orden).
5. Para que sea el estilo por defecto, cambia `"skin": "caramelo"` en `scripts/save_data.gd` y ponle `cost` 0.

Si un estilo no te convence, bórralo de `LIST` y `ORDER` (y su carpeta).

`tools/generar_estilos.py` es el script que generó acuarela, plano, pixel y noche (`tools/generar_piedras.py` hace las piedras de todos); puedes cambiar colores y formas ahí y volver a ejecutarlo con `python3 tools/generar_estilos.py`.
