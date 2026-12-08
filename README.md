# Brotes: puzzle de jardín (Godot 4.7)

Puzzle híbrido-casual para celular. El jugador toca grupos de 2 o más fichas iguales para cumplir metas en pocos movimientos y gana estrellas con las que decora un jardín.

Este proyecto es el paso a Godot del prototipo web. Tiene arte nuevo, sonidos y efectos, y está preparado para exportarse como `.aab` a Google Play.

## Qué incluye

- **Juego completo:** niveles generados (infinitos) agrupados en **capítulos de 15** (El jardín, El estanque, El huerto, El bosque, La colina, El invernadero y luego temporadas sin fin). Curva en sierra: los niveles 5, 10 y 15 de cada capítulo son difíciles y el siguiente es un respiro. Desde el capítulo 2 aparecen **piedras**, que se rompen con dos jugadas al lado. Los grupos de 5 crean una bomba (3×3) y los de 7 un rayo (fila + columna); las bombas y rayos se encadenan. Desde el nivel 5 aparece **maleza**: casillas que se limpian al jugar justo al lado.
- **Dificultad adaptativa:** al perder un nivel, el siguiente intento da +2 movimientos por cada fallo (hasta +6). Además, el juego estima la habilidad del jugador y ajusta el tamaño de las metas entre ×0.85 y ×1.2.
- **Meta de decoración:** 3 zonas del jardín con 8 decoraciones cada una (24 en total): El jardín, El estanque (se abre en el nivel 16) y El huerto (nivel 31).
- **Puntuación y clasificación global:** puntos por jugada (los grupos grandes, los obstáculos y las fichas especiales valen más) más un bono por movimientos sobrantes; ×1,5 en niveles difíciles. La puntuación total va a una tabla de Google Play Juegos (botón del trofeo).
- **Monetización real:** AdMob (anuncio recompensado de +5 movimientos, intersticial cada 2 victorias, consentimiento UMP) y Google Play Billing (compra "Quitar anuncios" con precio local, reconocimiento y restauración). En la PC se simula. Para activarlo con tus cuentas, ver `MONETIZACION.md`.
- **5 estilos de arte que se desbloquean con estrellas:** Caramelo (gratis), Noche (8), Acuarela (10), Plano (10) y Pixel (12). Se compran en la sección *Estilos de arte* del inicio y se cambian ahí o en *Ajustes* (engranaje). Cada uno con fichas, marco, fondo, colores y tipografía propios. Para añadir uno nuevo, ver `assets/skins/_plantilla/LEEME.md`.
- **Detalles de juego móvil:** partículas al romper fichas, caída con rebote, pista automática a los 5 s sin jugar, vibración, sonidos, botón atrás de Android, respeto de la muesca (zona segura) y guardado automático.
- **Panel del prototipo:** en *Ajustes* muestra habilidad estimada, fallos por nivel, anuncios vistos y los últimos eventos.

## Abrir y probar

1. Instala **Godot 4.7** (versión estándar, no la .NET): https://godotengine.org/download
2. En Godot: *Importar* y elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** para jugar en la PC. El clic del mouse funciona como un toque.

Prueba automática (juega 4 niveles sola y compra decoraciones):

```bash
godot --path . -- --autoplay
```

Si además defines la variable `SHOT_DIR` con una carpeta, guarda capturas en ella. Con `START_LVL=10` empieza en ese nivel (útil para revisar la curva de dificultad), con `START_SKIN=pixel` usa ese estilo de arte con `ROUNDS=1` juega un solo nivel y con `SKIN_TEST=1` prueba además el desbloqueo de estilos.

## Publicar en Google Play

> **Automático:** el repositorio trae un flujo de GitHub Actions que prueba el juego, compila el `.aab` y lo sube a Play Console. La configuración paso a paso está en `PUBLICAR.md`. Abajo están los pasos para hacerlo a mano desde tu computadora (necesarios al menos para la primera versión).

### 1. Preparar Godot para Android (una sola vez)

1. Instala **JDK 17** y el **Android SDK** (lo más fácil es instalar Android Studio). Usa las versiones de SDK y Build-Tools que pide la guía oficial: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
2. En Godot, *Editor → Gestionar plantillas de exportación → Descargar e instalar*.
3. En *Editor → Configuración del editor → Exportar → Android*, indica la ruta del Java SDK y la del Android SDK.
4. En el proyecto, *Proyecto → Instalar plantilla de compilación de Android*. Es obligatoria porque Google Play pide formato `.aab` (se genera con Gradle) y porque los plugins de AdMob y Billing la necesitan.
5. Configura AdMob y el producto de compra siguiendo `MONETIZACION.md`.

### 2. Datos de tu app

Abre *Proyecto → Exportar → Android* y revisa:

- **`package/unique_name`**: cambia `com.tuestudio.brotes` por tu propio identificador (por ejemplo `com.tunombre.brotes`). **No se puede cambiar después de publicar.**
- **`version/code`**: súbelo en 1 en cada versión que subas (1, 2, 3…). `version/name` es el texto visible ("0.1.0").
- **Target SDK:** Godot 4.7 apunta por defecto a la API 36, que es la que Google Play exige para apps nuevas desde el 31 de agosto de 2026.

### 3. Clave de firma

Crea tu clave de subida y **guárdala con copia de seguridad**; sin ella no podrás actualizar la app:

```bash
keytool -genkeypair -v -keystore brotes-upload.keystore -alias brotes -keyalg RSA -keysize 2048 -validity 10000
```

Ponla en *Exportar → Android → Keystore → Release* (ruta, alias y contraseña). También puedes usar las variables de entorno `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` y `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`. El archivo `.keystore` está en `.gitignore`: nunca lo subas a un repositorio.

### 4. Exportar

*Proyecto → Exportar → Android → Exportar proyecto*, desmarca "Exportar con depuración" y guarda `build/brotes.aab`. Antes de subirlo, prueba en un teléfono real con el botón de ejecución remota (icono de Android arriba a la derecha, con depuración USB activada en el teléfono).

### 5. Google Play Console

1. Crea la cuenta de desarrollador: https://play.google.com/console (pago único de US$25).
2. Crea la app, activa **Firma de apps de Google Play** y sube el `.aab`.
3. **Cuentas personales nuevas:** Google exige una **prueba cerrada con al menos 12 testers durante 14 días** antes de publicar en producción. Pásale el prototipo a tus testers desde aquí.
4. Completa la ficha. En `store/` tienes el icono de 512×512, el gráfico destacado de 1024×500 y 4 capturas de 1080×1920.
5. Completa los cuestionarios obligatorios: clasificación de contenido, **público objetivo** (recomiendo 13+ o 18+; si incluyes menores de 13 entras en la política de Familias, con reglas estrictas de anuncios), **"contiene anuncios"**, **Seguridad de los datos** y una **URL de política de privacidad** (obligatoria si hay anuncios).

## Estructura

```
project.godot          Configuración (vertical, 720×1280 base, renderer Compatibility)
export_presets.cfg     Preset de Android (.aab, arm64 + armv7)
scenes/main.tscn       Escena principal
scripts/
  main.gd              Tema, pantallas y botón atrás
  home.gd              Inicio: jardín, tienda, panel del prototipo
  game.gd              Pantalla de juego: metas, movimientos, ventanas
  board.gd             Tablero: lógica, animaciones, partículas, pistas
  level_gen.gd         Capítulos, generador de niveles y dificultad adaptativa
  ranking.gd           Clasificación global con Google Play Juegos (autoload Ranking)
  save_data.gd         Guardado y registro de eventos (autoload Save)
  monetization.gd      AdMob + Google Play Billing, simulados en PC (autoload Monetization)
  ads_config.gd        IDs de anuncios y del producto (lo único que editas)
  skins.gd             Lista de estilos de arte: colores, fuentes y archivos
  sfx.gd               Sonidos (autoload Sfx)
  ui_theme.gd          Botones, paneles y tipografías según el estilo elegido
addons/                Plugins de AdMob, Google Play Billing y Google Play Juegos
assets/skins/          Un estilo de arte por carpeta (+ _plantilla/LEEME.md)
assets/                Iconos, fuentes (OFL), sonidos, decoraciones del jardín
tools/                 Generadores del arte: estilos, piedras y zonas del jardín
store/                 Material para la ficha de Google Play
tests/autoplay.gd      Prueba automática (excluida de la exportación)
```

## Decisiones de diseño

Se tomaron como referencia análisis de tendencias del género casual. No se copió ningún juego.

- **Estilo cartoon acogedor ("cozy"):** fichas brillantes con relieve, de forma y símbolo distintos además del color, para que también se distingan con daltonismo.
- **Interfaz "premium" de botones gruesos con relieve**, un patrón que los puzzles híbridos están adoptando.
- **Un personaje gato** como elemento recurrente, porque los gatos y los personajes destacan en los iconos de juegos casuales.
- **Poco texto** en pantalla e icono con un solo motivo (la flor).

Referencias:

- AppTweak, tendencias en creatividades de juegos casuales: https://www.apptweak.com/en/aso-blog/creatives-trends-for-top-casual-mobile-games
- AppTweak, tendencias de iconos de juegos: https://www.apptweak.com/en/aso-blog/infographic-mobile-games-app-icon-trends
- AppSamurai, cómo los casuales perfeccionan la fórmula: https://appsamurai.com/blog/top-5-most-downloaded-casual-mobile-games/
- Pixune, guía de arte casual: https://pixune.com/blog/casual-game-art/

## Licencias

Las fuentes Fredoka, Nunito, Outfit, Patrick Hand y Jersey 10 usan la licencia SIL Open Font License (ver `assets/fonts/OFL-*.txt`). Los plugins de AdMob, Google Play Billing y Google Play Juegos tienen licencia MIT (ver `addons/`). El arte, los sonidos y el código se crearon para este proyecto.
