# Google Play Store: Páramo

Single source of truth for release packaging, Play Console status, declarations, assets, and store listing copy.

## Current Status

- **Package:** `com.kolibrika.paramo`
- **Current version (`pubspec.yaml`):** `1.0.1+3`
- **Android SDKs:** `minSdk 24` / `targetSdk 36` / `compileSdk 37`
- **Release `INTERNET` permission:** None (only present in Flutter's `debug`/`profile` manifests)
- **Play Console track:** **Closed testing**, `1.0.0+1` submitted on 22 Dec 2026 (*In review*)

## Metadata

- **Default language:** `English (United States) – en-US`
- **Type / Pricing:** App / Free
- **Category:** Productivity *(alternative: Health & Fitness)*
- **Tags:** `Productivity`, `Tools`, `Lifestyle`
- **Public email:** `zdlt.kolibrika@gmail.com`
- **Website:** `https://paramo.kolibrika.com`
- **Privacy Policy URLs:**
  - ES: `https://paramo.kolibrika.com/privacy`
  - EN: `https://paramo.kolibrika.com/privacy/en`
  - PT-BR: `https://paramo.kolibrika.com/privacy/pt`

## Release Build & Signing

Release builds require `android/key.properties` (gitignored) and `android/app/release.keystore` (gitignored). AGP fails explicitly if `key.properties` is missing. R8 (`isMinifyEnabled = true`, `isShrinkResources = true`) is enabled.

```bash
# Build signed .aab + .apk, verify with jarsigner/apksigner, and update store_assets/app-release.aab symlink
./scripts/build_release.sh

# Build only the .aab
./scripts/build_release.sh --aab-only

# Verify release signature
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab | head -n 20
```

> If Flutter prints `Release app bundle failed to strip debug symbols from native libraries` at the end while `build/app/outputs/bundle/release/app-release.aab` exists, the `.aab` is still valid for Play Console (known Flutter CLI / AGP 9 warning).

## Graphic Assets

- **App icon (`512 × 512` PNG, full square):** `store_assets/icon_512.png`
  - Master art: `store_assets/logo_master.png` (`1024 × 1024`)
  - Repo preview: `logo.png` (`512 × 512` circular)
  - Regenerate all Android mipmaps + adaptive drawables + store icon:
    ```bash
    ./scripts/svg_to_android_icons.sh
    ./scripts/svg_to_android_icons.sh --store-only
    ```
- **Feature graphic (`1024 × 500` PNG RGB, no transparency):**
  - `store_assets/feature_graphic_en.png`
  - `store_assets/feature_graphic_es.png`
  - Regenerate:
    ```bash
    uv run --offline --with pillow python scripts/generate_feature_graphic.py
    ```
- **Phone screenshots (`1080 × 2160` PNG):** `store_assets/screenshots/play_store/`
  - Suggested order: `02_intro.png`, `04_home.png`, `05_breathing_delay.png`, `05b_breathing_done.png`, `03_app_selection.png`, `07_stats.png`, `06_settings.png`, `01_permissions.png`

## Play Console Declarations

- **App access:** All functionality is available without special access (no login).
- **Ads:** No.
- **Health features:** No health features.
- **Target audience:** 13+ / 18+ (not directed to children).
- **Content rating (IARC):** Productivity / digital wellbeing, no sensitive content or purchases.
- **Data Safety:** Does not collect or share user data (100% on-device; no `INTERNET` permission in release).
- **`QUERY_ALL_PACKAGES`:** Not used (replaced with `<queries>` for `ACTION_MAIN` + `CATEGORY_LAUNCHER`). No declaration required.
- **`SCHEDULE_EXACT_ALARM`:** Optional special access granted by the user; falls back to `setAndAllowWhileIdle`. No Play Console form required (unlike `USE_EXACT_ALARM`).

### `FOREGROUND_SERVICE_SPECIAL_USE` *(submitted)*

- **Demo video (YouTube Unlisted):** https://youtube.com/shorts/lFvtRo4b4UA

```text
Maintains lightweight, user-initiated foreground-app monitoring using UsageStatsManager (250 ms idle, 1000 ms during an active session, paused when the screen is off) and displays an ongoing native chronometer notification with the remaining session countdown timer when the user opens a monitored app with a time limit.
```

### `PACKAGE_USAGE_STATS` *(if requested during review)*

```text
Detects foreground app switches locally for user-selected apps only.
```

### `SYSTEM_ALERT_WINDOW` *(if requested during review)*

```text
Displays the mindful pause/expiration overlays and the brief non-interactive floating pill reminder when switching apps during an active session.
```

## Remaining Rollout Steps

1. Wait for Closed testing build `1.0.0+1` to move out of *In review*.
2. Open **Closed testing → Manage track → Testers**, copy the **Join on Android / Join on the web** opt-in link, and share it directly (Google does not email testers automatically).
3. Collect at least **12 opted-in testers** continuously for **14 days** (encourage them to install, open, and send feedback).
4. After 14 days, apply for **Production** access, bump `+buildNumber` in `pubspec.yaml` if shipping updates, upload the new `.aab`, select countries, and submit for final review.

---

## Store Listing Copy

### English (`en-US`, default)

**Title (27 / 30)**
```text
Páramo: Mindful Screen Time
```

**Short description (79 / 80)**
```text
Take a breath before opening apps and set session limits. 100% offline, no ads.
```

**Full description**
```text
Páramo helps you interrupt automatic app opening with a calm pause and simple session limits.

Instead of hard locks or noisy dashboards, Páramo inserts a brief breathing moment before your selected apps open. You decide whether to keep going with a time limit or return to what you were doing.

HOW IT WORKS
1. Choose the apps where you want a mindful pause.
2. When you open one, Páramo shows a calm breathing screen for 1 to 30 seconds (default: 5 seconds).
3. Decide intentionally: stay mindful and close the app, or pick a session time limit.
4. When your time is up, Páramo gently prompts you to pause or extend the session.

KEY FEATURES
- Customizable breathing pause: adjust the delay from 1 to 30 seconds and customize the prompt message and background color.
- Flexible session limits: configure up to 3 quick options from 2, 5, 10, 15, 20, or 30 minutes.
- Ongoing countdown notification: see how much time remains in your active session directly in the notification shade.
- Discreet session reminder: switching apps during an active session shows a brief, non-interactive reminder.
- Local usage stats: review your pauses and sessions stored exclusively on your device, with an option to clear them anytime from Settings.
- Light, dark, and system themes using Plus Jakarta Sans typography.
- Available in English, Spanish, and Portuguese (Brazil).

PRIVACY BY DESIGN
- 100% offline: the release version does not even request the INTERNET permission.
- No accounts, no ads, no analytics, and no tracking.
- No AccessibilityService and no QUERY_ALL_PACKAGES: Páramo uses UsageStatsManager locally and only lists launchable apps you can choose from.
- Your configuration and statistics stay on your phone (cloud backup is disabled).

PERMISSIONS USED
- Usage Access (required): detects locally when a selected app opens.
- Display over other apps (required): shows the breathing pause and time-expired screens.
- Notifications (optional): displays the active session countdown timer.
- Exact Alarms (optional): triggers the time-expired reminder precisely; falls back safely if skipped.

Páramo is built by ZDLT Labs.
Questions or feedback: zdlt.kolibrika@gmail.com
Privacy policy: https://paramo.kolibrika.com/privacy/en
```

### Español (`es-419` / `es-ES`)

**Title (26 / 30)**
```text
Páramo: Tiempo de pantalla
```

**Short description (79 / 80)**
```text
Respira antes de abrir tus apps y reduce tu tiempo de pantalla. Local y gratis.
```

**Full description**
```text
Páramo te ayuda a interrumpir el hábito de abrir apps en automático con una pausa breve y límites de sesión simples.

En lugar de bloqueos rígidos o métricas ruidosas, Páramo agrega un momento de respiración antes de abrir las apps que tú eliges. Desde ahí decides con intención si continúas con un límite de tiempo o vuelves a lo que estabas haciendo.

CÓMO FUNCIONA
1. Selecciona las apps en las que quieres una pausa consciente.
2. Al abrir una de ellas, Páramo muestra una pantalla de respiración de 1 a 30 segundos (5 segundos por defecto).
3. Decide con intención: cierra la app y sigue con tu día, o elige un límite de tiempo para la sesión.
4. Cuando el tiempo termina, Páramo te recuerda pausar o extender la sesión.

FUNCIONES PRINCIPALES
- Pausa de respiración configurable: ajusta la duración entre 1 y 30 segundos, el mensaje y el color de fondo.
- Límites de sesión flexibles: elige hasta 3 opciones rápidas entre 2, 5, 10, 15, 20 o 30 minutos.
- Notificación con temporizador: consulta el tiempo restante de tu sesión activa directamente en la barra de notificaciones.
- Recordatorio discreto: al cambiar de app durante una sesión activa aparece un aviso breve y no interactivo.
- Estadísticas locales: consulta tus pausas y sesiones guardadas únicamente en tu teléfono, con opción para borrarlas desde Ajustes.
- Tema claro, oscuro o del sistema.
- Disponible en español, inglés y portugués (Brasil).

PRIVACIDAD DESDE EL DISEÑO
- 100 % sin conexión: la versión de producción ni siquiera solicita el permiso INTERNET.
- Sin cuentas, sin anuncios, sin analítica ni rastreo.
- Sin AccessibilityService ni QUERY_ALL_PACKAGES: usa UsageStatsManager localmente y solo lista apps lanzables.
- Tu configuración y tus estadísticas se quedan en tu dispositivo (copia en la nube desactivada).

PERMISOS UTILIZADOS
- Acceso de uso (obligatorio): detecta localmente cuándo se abre una app seleccionada.
- Mostrar sobre otras apps (obligatorio): muestra las pantallas de pausa y de tiempo agotado.
- Notificaciones (opcional): muestra la cuenta regresiva de la sesión activa.
- Alarmas exactas (opcional): dispara el recordatorio al finalizar exactamente el tiempo elegido; si se omite, usa un respaldo seguro.

Páramo está desarrollada por ZDLT Labs.
Dudas o comentarios: zdlt.kolibrika@gmail.com
Política de privacidad: https://paramo.kolibrika.com/privacy
```

### Português (`pt-BR`)

**Title (21 / 30)**
```text
Páramo: Tempo de tela
```

**Short description (79 / 80)**
```text
Respire antes de abrir seus apps e defina limites. 100% offline e sem anúncios.
```

**Full description**
```text
O Páramo ajuda você a interromper a abertura automática de apps com uma pausa tranquila e limites de sessão simples.

Em vez de bloqueios rígidos ou painéis barulhentos, o Páramo adiciona um breve momento de respiração antes de abrir os apps que você escolheu. Você decide com intenção se continua com um limite de tempo ou volta ao que estava fazendo.

COMO FUNCIONA
1. Escolha os apps em que deseja uma pausa consciente.
2. Ao abrir um deles, o Páramo exibe uma tela de respiração de 1 a 30 segundos (5 segundos por padrão).
3. Decida com intenção: feche o app e siga o seu dia, ou escolha um limite de tempo para a sessão.
4. Quando o tempo acabar, o Páramo lembra você de pausar ou estender a sessão.

PRINCIPAIS RECURSOS
- Pausa de respiração personalizável: ajuste a duração de 1 a 30 segundos, a mensagem e a cor de fundo.
- Limites de sessão flexíveis: configure até 3 opções rápidas entre 2, 5, 10, 15, 20 ou 30 minutos.
- Notificação com contagem regressiva: acompanhe o tempo restante da sessão ativa diretamente nas notificações.
- Lembrete discreto: ao alternar entre apps durante uma sessão ativa, aparece um aviso breve e não interativo.
- Estatísticas locais: veja suas pausas e sessões salvas apenas no seu aparelho, com opção de limpar tudo em Configurações.
- Tema claro, escuro ou do sistema.
- Disponível em português (Brasil), inglês e espanhol.

PRIVACIDADE DESDE O DESIGN
- 100% offline: a versão de produção nem sequer solicita a permissão INTERNET.
- Sem contas, sem anúncios, sem analytics e sem rastreamento.
- Sem AccessibilityService nem QUERY_ALL_PACKAGES: usa UsageStatsManager localmente e lista apenas apps iniciáveis.
- Suas configurações e estatísticas permanecem no dispositivo (backup na nuvem desativado).

PERMISSÕES USADAS
- Acesso de uso (obrigatório): detecta localmente quando um app selecionado é aberto.
- Sobrepor a outros apps (obrigatório): exibe as telas de pausa e de tempo esgotado.
- Notificações (opcional): mostra a contagem regressiva da sessão ativa.
- Alarmes exatos (opcional): dispara o lembrete exatamente ao fim do tempo escolhido; se ignorado, usa um fallback seguro.

O Páramo é desenvolvido pela ZDLT Labs.
Dúvidas ou feedback: zdlt.kolibrika@gmail.com
Política de privacidade: https://paramo.kolibrika.com/privacy/pt
```
