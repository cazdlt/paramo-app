# Plan de UX y Onboarding — Páramo

Documento de trabajo para retomar los cambios de onboarding, permisos, Home y Ajustes tras pruebas reales con usuarios (ej. F63).

## Hallazgos de las pruebas reales

1. **Demasiada fricción de configuración inicial**: el usuario siente que debe configurar todo (duración, límites, mensajes, permisos) antes de empezar, cuando debería ser: elegir apps y listo, con defaults sanos.
2. **Permisos poco claros, especialmente el 2.º (`Mostrar sobre otras apps`)**: abre una lista larga de todas las apps del teléfono. Sin instrucción explícita, la persona cree que ahí debe elegir/bloquear Instagram en vez de activar el permiso para **Páramo**.
3. **Convivencia ambigua con Bienestar Digital**: si la app ya está bloqueada por Bienestar Digital, no es evidente qué manda ni cómo se complementan ambas herramientas.
4. **Comportamientos no obvios**: al configurar los chips `2, 5, 10 min`, se puede pensar que ese límite queda fijo para siempre en vez de ser las opciones rápidas que se eligen *después de cada pausa*.

## Estado actual en el código

- Orden actual en `lib/main.dart`: `PermissionsScreen` → `IntroScreen` ("Elegir apps") → `HomeScreen`.
- `lib/screens/permissions_screen.dart`: muestra las 4 tarjetas a la vez (2 necesarias + 2 opcionales). `Acceso de uso` tiene `hint`; `Mostrar sobre otras apps` **no** tiene `hint`.
- `lib/screens/intro_screen.dart`: permite saltar a `AppSelectionScreen`, guarda `selected_apps`, pone `is_monitoring = true` y arranca el servicio.
- `lib/screens/home_screen.dart`: muestra estado, resumen de hoy, apps elegidas y tarjeta "Pantalla de pausa" (duplica acceso a Ajustes).
- `lib/screens/settings_screen.dart`: lista plana con live preview, apariencia, duración, límites, color, mensajes, pausa al salir y borrado de estadísticas.

## Flujo y arquitectura objetivo

### 1. Nuevo orden de onboarding
`Intro` → `Permisos (1 a 1)` → `Seleccionar apps` → `¡Listo! (Home activo)`

- **Intro (`IntroScreen`)**:
  - Explica brevemente qué hace Páramo y aclara en una línea que **no bloquea apps ni reemplaza Bienestar Digital** (agrega una pausa antes de entrar; si ya hay un límite activo en Bienestar Digital, ese bloqueo del sistema sigue mandando).
  - CTA principal: `Empezar` (lleva a Permisos).
- **Permisos 1 a 1 (`PermissionsScreen`)**:
  - Flujo paso a paso (1 de 4, 2 de 4, 3 de 4, 4 de 4), una sola pantalla/tarjeta enfocada a la vez.
  - Orden sugerido:
    1. **Acceso de uso** (obligatorio) — instrucción explícita: *"En la siguiente pantalla, busca **Páramo** y activa el interruptor. Luego vuelve aquí."*
    2. **Mostrar sobre otras apps** (obligatorio) — instrucción **muy** clara: *"En la siguiente pantalla verás todas tus apps. Busca **Páramo** (no tus redes) y activa el interruptor. Luego vuelve aquí."*
    3. **Notificaciones** (opcional, con botón visible `Omitir`) — explica qué ganas y qué pasa si lo saltas.
    4. **Alarmas exactas** (opcional, con botón visible `Omitir`) — explica qué ganas y qué pasa si lo saltas.
  - Si el usuario vuelve de Ajustes de Android sin haber activado el permiso obligatorio, mostrar un mensaje amable recordando qué app buscar (**Páramo**), no un error seco.
  - Mostrar progreso claro (ej. barra o `Paso 1 de 4` / etiqueta `Necesario` vs `Opcional`).
- **Seleccionar apps (`AppSelectionScreen`)**:
  - Paso final del onboarding: al confirmar al menos 1 app, guarda con defaults sanos (`delay_seconds = 5`, `time_limit_options = [2, 5, 10]`, `is_monitoring = true`), inicia el monitoreo y va directo a `HomeScreen`.
  - Incluir una nota breve opcional sobre Bienestar Digital (si ya bloqueaste una app allí, ese límite del sistema sigue vigente).
- **¡Listo! (`HomeScreen`)**:
  - Entra con el monitoreo ya activo y sin pedir ajustes extra.

### 2. Simplificar y clarificar `HomeScreen`
- Mantener el foco en lo esencial del día a día:
  - Estado principal (`Pausas activas` / `Desactivadas` + botón activar/desactivar).
  - Resumen de hoy (tap → `StatsScreen`).
  - Apps elegidas (tap/botón → `AppSelectionScreen`).
- **Mover la tarjeta "Pantalla de pausa" fuera del Home** (queda accesible desde `Ajustes`).
- Mantener el botón de `Ajustes` arriba a la derecha, claro y discreto.

### 3. Simplificar `SettingsScreen` y separar `Avanzado`
- **Sección principal (simple y obvia)**:
  - Apariencia (`Sistema` / `Claro` / `Oscuro`).
  - Duración de la pausa (con mini ayuda: *"Cuántos segundos esperas antes de que te pregunte si entrar."*).
  - Opciones al entrar / Límites de tiempo (aclarar explícitamente: *"Después de cada pausa te preguntaremos cuánto tiempo quieres entrar. Estos son los botones que aparecerán."*).
- **Sección `Avanzado` (idealmente plegada por defecto con `ExpansionTile` o similar)**:
  - Color de la pantalla de pausa + preview.
  - Mensajes personalizados (pausa y al terminar).
  - Pausar al salir de la app (`pauseTimerOnLeave`).
  - Datos (`Borrar estadísticas`).
- Nota sobre Bienestar Digital (o breve sección de ayuda/notas) explicando la convivencia.

### 4. Claridad de copy (ES / EN / PT)
- Actualizar `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb` y `lib/l10n/app_pt.arb`.
- Regenerar con `flutter gen-l10n`.
- Revisar que el lenguaje sea directo y humano (sin jerga técnica como `overlay`, `system alert window`, etc.).

## Archivos a modificar al implementar

- `lib/main.dart` — invertir estado inicial a `Intro` → `Permisos` → `Select apps` → `Home` (y respetar usuarios existentes que ya tienen `selected_apps` o permisos otorgados).
- `lib/screens/intro_screen.dart` — copy de convivencia con Bienestar Digital y botón que lleva a Permisos.
- `lib/screens/permissions_screen.dart` — convertir a wizard 1 a 1 con instrucciones muy claras para buscar **Páramo** y botones `Omitir` en los 2 opcionales.
- `lib/screens/app_selection_screen.dart` — modo onboarding opcional (texto de cierre tipo `Activar` / `Empezar`) y nota breve de Bienestar Digital.
- `lib/screens/home_screen.dart` — quitar tarjeta "Pantalla de pausa" del Home y dejar solo estado, hoy y apps elegidas.
- `lib/screens/settings_screen.dart` — clarificar textos (sobre todo límites `2, 5, 10`) y mover personalización secundaria + `pauseTimerOnLeave` + `Borrar estadísticas` a una sección `Avanzado` plegable.
- `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb`, `lib/l10n/app_pt.arb` + `flutter gen-l10n`.

## Checklist de verificación al implementar

- [ ] Probar flujo limpio (sin permisos ni `has_seen_intro`): `Intro` → `Permisos 1/4..4/4` → `AppSelection` → `Home` activo.
- [ ] Probar omitiendo `Notificaciones` y `Alarmas exactas`: permite avanzar igual y activar monitoreo.
- [ ] Probar usuario existente con permisos + apps ya configuradas: entra directo a `Home`.
- [ ] Correr `flutter gen-l10n` y `flutter analyze`.
- [ ] Verificar copy en ES, EN y PT.
