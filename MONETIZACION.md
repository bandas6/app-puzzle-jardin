# Anuncios, compras y clasificación global

El código ya está integrado con dos plugins incluidos en `addons/`:

| Plugin | Versión | Para qué |
|---|---|---|
| Poing Studios **godot-admob-plugin** | 5.1.0 | Anuncios recompensados, intersticiales y consentimiento (UMP) |
| **GodotGooglePlayBilling** (oficial de Godot) | 3.3.0 | Compra única "Quitar anuncios" |
| **GodotPlayGameServices** (godot-sdk-integrations) | 3.4.0 | Clasificación global con Google Play Juegos |

Todo pasa por `scripts/monetization.gd`; la configuración está en `scripts/ads_config.gd`.

**En la PC** los plugins no existen, así que el juego simula anuncios y compras (verás `[monetización] anuncios: simulados · compras: simuladas` en la consola). **En Android** usa los reales. No hay que cambiar nada para pasar de uno a otro.

## Lo que hace el código

- **Al abrir el juego:** pide el consentimiento de privacidad (UMP) si el usuario está en la UE, el Reino Unido o Suiza. Después inicia AdMob y precarga un anuncio recompensado y uno intersticial. Si una carga falla, reintenta con espera creciente.
- **"+5 movimientos" (recompensado):** solo da el premio cuando AdMob confirma la recompensa. Si no hay anuncio disponible, avisa con un mensaje y vuelve a abrir la ventana de derrota.
- **Intersticial:** cada 2 victorias, nunca si se compró "Quitar anuncios".
- **Compra "Quitar anuncios":** muestra el precio real de Google Play en la moneda local. La compra se **reconoce** (acknowledge) automáticamente; si no se reconoce en 3 días, Google la reembolsa. Las compras pendientes (pago en efectivo, por ejemplo) se activan cuando se confirman.
- **Restaurar:** al conectar con Google Play revisa las compras del usuario. Si reinstala o cambia de teléfono, recupera "Quitar anuncios"; si la compra fue reembolsada, la quita.
- **Ajustes → "Privacidad de anuncios":** aparece solo cuando la ley lo exige, para que el usuario cambie su consentimiento.
- Las compilaciones de **depuración usan siempre anuncios de prueba**.

## Pasos para activarlo

### AdMob

1. Crea la cuenta en https://admob.google.com y **registra la app** (Android).
2. Copia el **App ID** (`ca-app-pub-XXXX~YYYY`) en *Proyecto → Configuración del proyecto → General → Admob → Android → App Id*. Hoy tiene el App ID de prueba de Google.
3. Crea dos **bloques de anuncios**: *Recompensado* e *Intersticial*. Pega sus IDs (`ca-app-pub-XXXX/ZZZZ`) en `REWARDED_ANDROID` e `INTERSTITIAL_ANDROID` dentro de `scripts/ads_config.gd`.
4. En AdMob, *Privacidad y mensajería*, crea un mensaje **RGPD** (y, si quieres, uno para estados de EE. UU.). Sin ese mensaje, el formulario de consentimiento no aparece.
5. Publica el archivo **app-ads.txt** en el sitio web que declares en Play Console (AdMob te da el contenido).
6. **Nunca hagas clic en tus anuncios reales.** Para probar en tu teléfono, agrégalo como *dispositivo de prueba* en AdMob.

### Google Play Billing

1. Sube primero una versión (puede ser a prueba interna) con el plugin incluido. Play Console no deja crear productos hasta que la app tiene el permiso de facturación.
2. *Monetizar → Productos → Productos únicos*: crea `remove_ads` (debe coincidir con `REMOVE_ADS_ID` en `ads_config.gd`), ponle precio y **actívalo**.
3. *Configuración → Pruebas de licencias*: agrega tu cuenta de Google. Así compras sin que se cobre dinero real.
4. Instala la app desde el enlace de la **prueba interna** (no desde la PC) para que la compra funcione.

### Exportar con los plugins

1. *Proyecto → Instalar plantilla de compilación de Android* (obligatoria; el preset ya usa Gradle).
2. *Proyecto → Configuración del proyecto → Plugins*: confirma que **AdMob** y **GodotGooglePlayBilling** están activados.
3. Exporta. Los permisos de Internet y estado de red ya están en el preset.

### Clasificación global (Google Play Juegos)

El juego sube la **puntuación total** del jugador (la suma de su mejor puntaje en cada nivel) a una tabla de Google Play Juegos. El botón del trofeo en el inicio muestra los 10 mejores del mundo, tu posición y un botón para abrir la tabla completa de Google. En la PC solo muestra tu puntuación y tus mejores niveles; no inventa otros jugadores.

1. En Play Console, *Crecimiento → Servicios de juegos de Play → Configuración y administración → Configuración*: crea el proyecto de Servicios de juegos.
2. Agrega una **credencial de Android** con el nombre del paquete (`com.tuestudio.brotes` o el tuyo) y la huella **SHA-1 de la clave de firma de apps de Google Play** (*Configuración → Integridad de la app*). Agrega otra con la SHA-1 de tu clave de subida si vas a probar instalando el `.aab` tú mismo.
3. *Tablas de clasificación → Crear*: nombre "Puntuación total", formato **numérico**, orden **más alto es mejor**. Copia su ID (empieza con `Cgk`) en `LEADERBOARD_TOTAL` dentro de `scripts/ads_config.gd`.
4. Copia el **ID del proyecto de juego** (el número de la parte superior de la página) en *Proyecto → Exportar → Android → godot_play_game_services/game_id*.
5. Mientras el proyecto de Servicios de juegos no esté publicado, solo pueden entrar las cuentas que agregues como **testers** en esa sección.
6. Publica los cambios de Servicios de juegos junto con la versión del juego.

Google guarda solo la mejor puntuación de cada jugador, así que el juego la puede subir cada vez que gana un nivel sin problema.

## Antes de publicar con anuncios

- Marca **"Contiene anuncios"** en Play Console.
- En **Seguridad de los datos**, declara lo que recopila AdMob: identificadores del dispositivo (ID de publicidad), datos de uso, diagnóstico y ubicación aproximada.
- Publica una **política de privacidad** que mencione AdMob y Google Play Billing.
- La clasificación máxima de anuncios es **PG** (`MAX_AD_RATING`). Si tu público objetivo incluye menores de 13, entras en la política de Familias y debes usar "G" y otras reglas.

## Fuentes

- Plugin AdMob: https://github.com/poingstudios/godot-admob-plugin
- Plugin Billing: https://github.com/godot-sdk-integrations/godot-google-play-billing
- Godot, compras integradas: https://docs.godotengine.org/en/stable/tutorials/platform/android/android_in_app_purchases.html
- AdMob, anuncios de prueba: https://developers.google.com/admob/android/test-ads
- AdMob, consentimiento UMP: https://developers.google.com/admob/android/privacy
- Google Play, reconocer compras: https://developer.android.com/google/play/billing/integrate#process
- Plugin de Google Play Juegos: https://github.com/godot-sdk-integrations/godot-play-game-services
- Google Play Juegos, tablas de clasificación: https://developer.android.com/games/pgs/leaderboards
