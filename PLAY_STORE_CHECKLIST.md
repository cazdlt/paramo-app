# Guía de Preparación para Google Play Store — Páramo

Paquete configurado: `com.kolibrika.paramo`
Versión actual (`pubspec.yaml`): `1.0.0+1`
SDKs Android: `minSdk 24`, `targetSdk 36`, `compileSdk 37`
Permiso `INTERNET` en release: **no solicitado** (solo presente en manifests de `debug` y `profile` agregados por Flutter).

---

## 1. Firma de Release (`android/key.properties`)

El proyecto ya cuenta con `android/app/release.keystore` y `build.gradle.kts` ya está preparado para leer `android/key.properties` (ignorado en git). R8 (`isMinifyEnabled = true`, `isShrinkResources = true`) ya está habilitado.

**Estado actual:** ya se generó un keystore nuevo (`PKCS12`, RSA 2048, alias `upload`, DN `CN=ZDLT Labs, O=ZDLT Labs, L=Bogota, C=CO`), se creó `android/key.properties` (`chmod 600`, ignorado en git), ambos quedaron respaldados en 1Password (vault `Personal`), y `build/app/outputs/bundle/release/app-release.aab` ya quedó compilado y verificado (`jar verified.`, firma `ZDLT Labs`).

1. Si necesitas verificar el alias del keystore existente:
   ```bash
   keytool -list -v -keystore android/app/release.keystore
   ```
2. Crea el archivo `android/key.properties` con tus credenciales:
   ```properties
   storePassword=TU_STORE_PASSWORD
   keyPassword=TU_KEY_PASSWORD
   keyAlias=TU_KEY_ALIAS
   storeFile=release.keystore
   ```
3. Compila el App Bundle firmado para Play Console:
   ```bash
   flutter build appbundle --release
   ```
   Salida esperada: `build/app/outputs/bundle/release/app-release.aab`
   > **Nota sobre símbolos de depuración:** si Flutter muestra `Release app bundle failed to strip debug symbols from native libraries` al final pero existe `build/app/outputs/bundle/release/app-release.aab`, el paquete `.aab` sí se generó correctamente y es válido para subirlo a Play Console (es un aviso conocido entre Flutter CLI y AGP 9; en Play Console solo podría aparecer una advertencia no bloqueante sobre símbolos nativos C/C++).
4. Verifica que el `.aab` esté firmado con tu keystore de release (no debug):
   ```bash
   jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab | head -n 20
   ```

---

## 2. Política de Privacidad (URL pública lista)

Ya está publicada en Cloudflare Workers (`paramo-site`, cuenta `strtchy` / zona `kolibrika.com`, código versionado en `site/worker.js` y `site/wrangler.jsonc`):
- **Landing:** `https://paramo.kolibrika.com/`
- **Política (ES):** `https://paramo.kolibrika.com/privacy`
- **Política (EN):** `https://paramo.kolibrika.com/privacy/en`

### Contenido publicado (resumen)

> **Política de Privacidad — Páramo**
> Última actualización: 21 de diciembre de 2026
>
> Páramo es una aplicación de bienestar digital desarrollada por ZDLT Labs. La aplicación funciona de manera 100 % local en tu dispositivo y ni siquiera solicita el permiso `INTERNET` en su versión de producción.
>
> **Datos que NO recopilamos**
> - No recopilamos, transmitimos, almacenamos en servidores externos ni compartimos información personal, identificadores de dispositivo, historial de navegación, contraseñas ni contenido de pantalla.
> - No utilizamos SDKs de analítica de terceros ni publicidad.
>
> **Permisos del sistema y su uso local**
> - **Acceso de uso (`PACKAGE_USAGE_STATS`):** se utiliza únicamente en el dispositivo para detectar qué aplicación está en primer plano (`UsageStatsManager.queryEvents()`) y mostrar la pantalla de pausa consciente cuando abres una app que tú seleccionaste.
> - **Mostrar sobre otras apps (`SYSTEM_ALERT_WINDOW`):** permite mostrar las pantallas de pausa/tiempo agotado y el recordatorio flotante discreto al cambiar de app durante una sesión activa.
> - **Lista de aplicaciones (sin `QUERY_ALL_PACKAGES`):** se consulta localmente mediante `<queries>` (`ACTION_MAIN` + `CATEGORY_LAUNCHER`) únicamente para poblar el selector de apps lanzables que el usuario decide monitorear.
> - **Servicio en primer plano (`FOREGROUND_SERVICE_SPECIAL_USE`), Notificaciones (`POST_NOTIFICATIONS`), Alarmas exactas (`SCHEDULE_EXACT_ALARM`) y Arranque (`RECEIVE_BOOT_COMPLETED`):** mantienen el servicio ligero de monitoreo iniciado por el usuario, muestran el temporizador de la sesión activa, disparan el recordatorio exacto al finalizar el tiempo y reanudan el monitoreo tras reiniciar el dispositivo.
>
> **Almacenamiento local**
> Tu lista de aplicaciones seleccionadas, configuración de pausas (`monitor_config.json` y preferencias locales) y estadísticas de sesiones (base SQLite local `mindful_stats.db`) se guardan exclusivamente en tu dispositivo (`android:allowBackup="false"` para evitar copias en la nube y restaurar `is_monitoring = true` sin permisos en otro equipo). Puedes borrar las estadísticas desde Ajustes o eliminar todos los datos desinstalando la aplicación.
>
> **Contacto**
> Para dudas sobre esta política, escribe a: `zdlt.kolibrika@gmail.com`

---

## 3. Declaraciones en Google Play Console

La app ya **no** usa `AccessibilityService` (fue reemplazado por polling adaptativo con `UsageStatsManager`), por lo que ya no aplica la declaración ni el video obligatorio de Accesibilidad.

### A. Visibilidad de apps (`<queries>`)
- Ya **no** se solicita `QUERY_ALL_PACKAGES` en `AndroidManifest.xml`; se reemplazó por un bloque `<queries>` limitado a apps lanzables (`ACTION_MAIN` + `CATEGORY_LAUNCHER`), por lo que no se requiere declaración especial en Play Console.

### B. `FOREGROUND_SERVICE_SPECIAL_USE`
- **Justificación sugerida:**
  > Maintains lightweight, user-initiated foreground-app monitoring using `UsageStatsManager` (`250 ms` idle, `1000 ms` during an active session, paused when the screen is off) and displays an ongoing native chronometer notification with the remaining session countdown timer when the user opens a monitored app with a time limit.

### C. `SCHEDULE_EXACT_ALARM`
- **Justificación sugerida:**
  > Triggers the time-expired reminder screen at the exact moment the user-selected session limit ends. Falls back gracefully to `setAndAllowWhileIdle` if exact alarm access is not granted.

### D. `PACKAGE_USAGE_STATS` y `SYSTEM_ALERT_WINDOW`
- Si Play Console solicita aclaración en la revisión:
  - **`PACKAGE_USAGE_STATS`:** detects foreground app switches locally for user-selected apps only.
  - **`SYSTEM_ALERT_WINDOW`:** displays the mindful pause/expiration overlays and the brief non-interactive floating pill reminder when switching apps during an active session.

### E. Seguridad de los datos (Data Safety)
- **¿Tu app recopila o comparte alguno de los tipos de datos de usuario obligatorios?** -> **No** (todo se procesa y guarda localmente en el dispositivo; no hay permiso `INTERNET` en release).

### F. Clasificación de contenido (IARC) y Categoría
- Completar el cuestionario IARC en Play Console (herramienta de productividad / bienestar digital, sin contenido sensible ni compras).
- Categoría sugerida: **Productividad** o **Salud y bienestar**.

---

## 4. Activos gráficos y ficha de tienda

Preparar y subir en **Crecimiento > Presencia en Google Play Store > Ficha de Play Store**:
- **Ícono de la app:** 512 × 512 px, PNG de 32 bits (8 bits por canal) a cuadrado completo (sin esquinas redondeadas preaplicadas, Google Play aplica su propia máscara).
  - **Listo:** arte master en `store_assets/logo_master.png` (1024 × 1024, acuarela de frailejón con sol de páramo) y todos los derivados generados:
    - `store_assets/icon_512.png` (512 × 512 cuadrado completo para Play Console)
    - `logo.png` (512 × 512 circular para preview del repo)
    - `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png` (circulares 48–192 px)
    - `android/app/src/main/res/drawable/ic_launcher_{background,foreground}.png` (432 × 432 con encuadre en zona segura 72dp/108dp y bleed de paralaje para `mipmap-anydpi-v26/ic_launcher*.xml`)
  - Para regenerar todos los íconos si cambia el master (`store_assets/logo_master.png` o un `.svg`):
    ```bash
    ./scripts/svg_to_android_icons.sh
    ```
    *(Para generar solo el ícono de Play Store: `./scripts/svg_to_android_icons.sh --store-only`.)*
- **Gráfico de funciones (Feature Graphic):** 1024 × 500 px, PNG RGB sin transparencia.
  - **Listo:** `store_assets/feature_graphic_en.png` y `store_assets/feature_graphic_es.png` (versión clara, acuarela continua con `Plus Jakarta Sans` y `MistPalette.light`).
  - Para regenerar:
    ```bash
    uv run --offline --with pillow python scripts/generate_feature_graphic.py
    ```
- **Capturas de pantalla de teléfono (pendiente):** mínimo 2 (recomendado 4–6, relación 16:9 o 9:16, mostrando permisos, selector de apps, pantalla de respiración con el halo, recordatorio flotante de sesión y estadísticas).
- **Título en Play Store (máx. 30 caracteres):**
  - **EN (predeterminado):** `Páramo: Mindful Screen Time` *(27 caracteres)*
  - **ES (`es-419` / `es-ES`):** `Páramo: Tiempo de pantalla` *(26 caracteres)* o `Páramo: Menos tiempo de uso` *(27 caracteres)*
- **Descripción corta (máx. 80 caracteres):**
  - **EN:** `Take a breath before opening apps and set session limits. 100% offline, no ads.` *(79 caracteres)*
  - **ES:** `Respira antes de abrir tus apps y reduce tu tiempo de pantalla. Local y gratis.` *(79 caracteres)*
- **Descripción completa (máx. 4000 caracteres):** describir el momento de respiración antes de abrir apps, límites de sesión configurables, recordatorio flotante discreto, estadísticas locales y enfoque sin `AccessibilityService`, sin recopilación de datos ni permiso de internet.

---

## 5. Flujo manual paso a paso en Google Play Console

1. **Crear la app:** en Play Console -> **Todas las apps > Crear app**, ingresa el nombre (`Páramo: Mindful Screen Time` en inglés o `Páramo: Tiempo de pantalla` en español), idioma predeterminado, tipo **App** y **Gratis**.
2. **Panel de configuración inicial (Contenido de la app):**
   - **Política de privacidad:** pega la URL pública donde alojaste el borrador de la sección 2.
   - **Acceso a la app:** selecciona *Todas las funciones están disponibles sin acceso especial* (no requiere login).
   - **Anuncios:** *No, mi app no contiene anuncios*.
   - **Clasificación de contenido (IARC):** completa el cuestionario (Productividad / Bienestar digital, sin violencia ni compras).
   - **Público objetivo:** selecciona mayores de 13/18 años según corresponda (no dirigida a niños).
   - **Seguridad de los datos (Data Safety):** indica que no recopilas ni compartes datos de usuario.
   - **Declaraciones de permisos:** completa `FOREGROUND_SERVICE_SPECIAL_USE` y `SCHEDULE_EXACT_ALARM` usando los textos de la sección 3 (ya no aplica `QUERY_ALL_PACKAGES`).
3. **Ficha de Play Store:** sube el ícono (512 × 512 corregido), gráfico de funciones, capturas y descripciones de la sección 4.
4. **Prueba cerrada (obligatoria con cuenta personal):**
   - Ve a **Pruebas > Prueba cerrada > Crear pista**, sube `app-release.aab` firmado y agrega una lista de correos de al menos **12 testers**.
   - Envía la versión a revisión, comparte el enlace de opt-in con tus testers y asegúrate de que al menos 12 permanezcan inscritos durante **14 días continuos**.
5. **Producción:** cumplidos los 14 días, ve a **Producción > Crear nueva versión**, sube el `.aab` (incrementando `+buildNumber` en `pubspec.yaml` si haces cambios), selecciona países y envía a revisión final.
