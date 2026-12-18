# Guía de Preparación para Google Play Store — Extra Mind Time

Paquete configurado: `com.kolibrika.extra_mind_time`

---

## 1. Firma de Release (`android/key.properties`)

El proyecto ya cuenta con `android/app/release.keystore` y `build.gradle.kts` ya está preparado para leer `android/key.properties` (ignorado en git).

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

## 2. Política de Privacidad (URL pública obligatoria)

Google Play exige una URL pública (por ejemplo en tu dominio `kolibrika` o GitHub Pages) tanto en la ficha de la tienda como para justificar el uso de `AccessibilityService`.

### Borrador listo para publicar

> **Política de Privacidad — Extra Mind Time**
> Última actualización: [FECHA]
>
> Extra Mind Time es una aplicación de bienestar digital desarrollada por Kolibrika. Tu privacidad es prioritaria: la aplicación funciona de manera 100 % local en tu dispositivo.
>
> **Datos que NO recopilamos**
> - No recopilamos, almacenamos en servidores externos ni compartimos información personal, identificadores de dispositivo, historial de navegación, contraseñas ni contenido de pantalla.
> - No utilizamos SDKs de analítica de terceros ni publicidad.
>
> **Uso de la API AccessibilityService**
> Extra Mind Time utiliza `AccessibilityService` únicamente para detectar el evento de cambio de ventana en primer plano (`TYPE_WINDOW_STATE_CHANGED`) cuando abres una de las aplicaciones que tú mismo seleccionaste. La configuración `canRetrieveWindowContent` está desactivada: la app no puede leer ni acceder al texto o contenido de tu pantalla.
>
> **Almacenamiento local**
> Tu lista de aplicaciones seleccionadas, configuración de pausas y estadísticas de sesiones se guardan exclusivamente en el almacenamiento local de tu dispositivo y se eliminan si desinstalas la aplicación.
>
> **Contacto**
> Para dudas sobre esta política, escribe a: [TU_CORREO_DE_SOPORTE]

---

## 3. Declaraciones en Google Play Console

### A. AccessibilityService (Política > Contenido de la app > API de accesibilidad)
- **Justificación sugerida (en inglés/español según consola):**
  > Extra Mind Time is a digital wellbeing app that helps users reduce impulsive app usage by displaying a brief mindful pause screen and optional session time limit before opening user-selected apps. It uses `AccessibilityService` exclusively to listen for `TYPE_WINDOW_STATE_CHANGED` events (`canRetrieveWindowContent="false"`) so it can detect when a user-selected app enters the foreground immediately without battery-draining background polling. It never reads screen content, keystrokes, or personal data, and all processing happens locally on the device.
- **Video de demostración obligatorio:**
  Graba un video corto (15–30 s, sin editar en exceso) en un teléfono real mostrando:
  1. La pantalla de permisos de la app y el diálogo de divulgación destacada (*Accessibility Service Disclosure*).
  2. El paso a Ajustes del sistema -> Accesibilidad -> activar **Extra Mind Time**.
  3. Abrir una app seleccionada y ver cómo aparece la pantalla de pausa consciente.

### B. `QUERY_ALL_PACKAGES`
- **Justificación sugerida:**
  > The app allows the user to choose which installed applications they want to monitor with mindful pauses. It queries launchable apps (`ACTION_MAIN` + `CATEGORY_LAUNCHER`) locally on the device solely to populate the app selection list. No installed-app inventory is ever transmitted off the device.

### C. `FOREGROUND_SERVICE_SPECIAL_USE` y `SCHEDULE_EXACT_ALARM`
- **Foreground Service (`specialUse`):**
  > Maintains lightweight, user-initiated monitoring and displays an ongoing notification with the remaining session countdown timer when the user opens a monitored app with a time limit.
- **Exact Alarms (`SCHEDULE_EXACT_ALARM`):**
  > Triggers the time-expired reminder screen at the exact moment the user-selected session limit ends.

### D. Seguridad de los datos (Data Safety)
- **¿Tu app recopila o comparte alguno de los tipos de datos de usuario obligatorios?** -> **No** (todo se procesa y guarda localmente en el dispositivo).

### E. Clasificación de contenido (IARC) y Categoría
- Completar el cuestionario IARC en Play Console (herramienta de productividad / bienestar digital, sin contenido sensible ni compras).
- Categoría sugerida: **Productividad** o **Salud y bienestar**.

---

## 4. Activos gráficos y ficha de tienda

Preparar y subir en **Crecimiento > Presencia en Google Play Store > Ficha de Play Store**:
- **Ícono de la app:** 512 × 512 px (PNG de 32 bits, sin transparencia en bordes no adaptativos).
- **Gráfico de funciones (Feature Graphic):** 1024 × 500 px (PNG o JPEG).
- **Capturas de pantalla de teléfono:** mínimo 2 (recomendado 4–6, relación 16:9 o 9:16, mostrando bienvenida/permisos, selector de apps, pantalla de pausa con el halo respiratorio y estadísticas).
- **Descripción corta (máx. 80 caracteres):**
  `Pausas conscientes y límites de tiempo antes de abrir tus apps.`
- **Descripción completa (máx. 4000 caracteres):** describir el flujo de pausa antes de abrir apps, límites de sesión configurables, estadísticas locales y enfoque sin recopilación de datos.

---

## 5. Flujo paso a paso en Google Play Console

1. **Crear la app:** en Play Console -> **Todas las apps > Crear app**, ingresa el nombre (`Extra Mind Time`), idioma predeterminado, tipo **App** y **Gratis**.
2. **Panel de configuración inicial (Contenido de la app):**
   - **Política de privacidad:** pega la URL pública donde alojaste el borrador de la sección 2.
   - **Acceso a la app:** selecciona *Todas las funciones están disponibles sin acceso especial* (no requiere login).
   - **Anuncios:** *No, mi app no contiene anuncios*.
   - **Clasificación de contenido (IARC):** completa el cuestionario (Productividad / Bienestar digital, sin violencia ni compras).
   - **Público objetivo:** selecciona mayores de 13/18 años según corresponda (no dirigida a niños).
   - **Seguridad de los datos (Data Safety):** indica que no recopilas ni compartes datos de usuario.
   - **Declaraciones de permisos:** completa los formularios de `AccessibilityService` (adjuntando el enlace de YouTube oculto/no listado del video), `QUERY_ALL_PACKAGES`, `FOREGROUND_SERVICE_SPECIAL_USE` y `SCHEDULE_EXACT_ALARM` usando los textos de la sección 3.
3. **Ficha de Play Store:** sube el ícono, gráfico de funciones, capturas y descripciones de la sección 4.
4. **Prueba cerrada (obligatorio si tu cuenta personal es posterior a nov. 2023):**
   - Ve a **Pruebas > Prueba cerrada > Crear pista**, sube `app-release.aab` y agrega una lista de correos de al menos **12 testers**.
   - Envía la versión a revisión, comparte el enlace de opt-in con tus testers y asegúrate de que al menos 12 permanezcan inscritos durante **14 días continuos**.
5. **Producción:** cumplidos los 14 días (o directamente si tu cuenta es de organización / anterior a nov. 2023), ve a **Producción > Crear nueva versión**, sube el `.aab` (incrementando `+buildNumber` en `pubspec.yaml` si haces cambios), selecciona países y envía a revisión final.
