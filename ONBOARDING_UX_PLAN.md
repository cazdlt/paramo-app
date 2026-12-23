# Plan de UX y Onboarding — Páramo

Documento de trabajo para los cambios de onboarding, permisos, Home y Ajustes tras pruebas reales con usuarios y revisión de copy/flujo.

## Hallazgos y feedback

1. **Demasiado texto y tono corporativo en el onboarding**: la portada (`IntroScreen`) y el flujo actual tienen demasiado texto en tarjetas (`01 / 02 / 03`, notas de Bienestar Digital, cajas largas en permisos) y poco espacio, claridad y sensación de "respiro".
2. **Salto brusco a permisos sin avisar**: al tocar `Empezar` cae directo a pedir permisos del sistema sin transición ni contexto.
3. **Permisos: mucho texto donde no hace falta, poco en el "para qué"**:
   - Los títulos usan nombres técnicos de Android (`Acceso de uso`, `Mostrar sobre otras apps`) en vez de explicar *para qué sirven*.
   - Pedir 4 permisos seguidos (2 obligatorios + 2 opcionales) añade demasiada fricción; conviene dejar solo los 2 obligatorios en el onboarding y visibilizar los 2 opcionales después en Home y Ajustes.
   - En **Acceso de uso** (permiso 1) no toca buscar en una lista: solo activar el interruptor y volver a Páramo.
   - En **Mostrar sobre otras apps** (permiso 2) sí aparece la lista de todas las apps: toca buscar **Páramo** (no tus redes), activar el interruptor y volver a Páramo.
4. **Salto directo a la lista de apps sin contexto**: tras permisos entra de golpe a la lista completa de apps sin explicación ni respiro.
5. **Falta cierre (`¡Listo!`) y guía de qué hacer**: al confirmar apps cae directo a Home sin confirmar que ya está funcionando ni mostrar qué esperar.
6. **Conflicto de vocabulario en Ajustes → Avanzado**: *"Pausar al salir de la app"* confunde con el concepto central de **"pausa / respirar"**. Reservar *"pausa"* exclusivamente para el respiro antes de entrar y usar *"tiempo" / "temporizador"* para el límite de uso.
7. **Apps elegidas en Ajustes**: hoy solo se editan desde Home; también deberían aparecer en Ajustes para que toda la configuración viva en un mismo lugar.

## Flujo y arquitectura objetivo

### 1. Nuevo orden de onboarding
`Portada (respiro)` → `Puente ("2 permisos rápidos")` → `Permiso 1` → `Permiso 2` → `Elegir apps` → `¡Listo! (+ Probar pausa)` → `Home`

- **Portada (`IntroScreen`)**:
  - Ultra limpia y respirable: halo respirando más grande como protagonista, mucho espacio en blanco.
  - Título corto: *"Un respiro antes de entrar."*
  - Una sola línea suave debajo: *"Sin bloqueos. Solo una pausa breve antes de abrir tus apps."*
  - Quitar la tarjeta `01 / 02 / 03` y la nota de Bienestar Digital de la portada (Bienestar Digital permanece solo en Ajustes).
  - CTA principal: `Empezar`.

- **Puente antes de permisos**:
  - Pantalla intermedia liviana para avisar qué viene antes de abrir ajustes del sistema.
  - Título: *"Primero, 2 permisos rápidos."*
  - Subtítulo (1–2 líneas): *"Android los necesita para notar cuando abres una app y mostrarte la pausa. Todo queda en tu teléfono."*
  - Mini indicador del recorrido: `Permisos → Tus apps → Listo`.
  - CTA: `Continuar`.

- **Permisos 1 a 1 (`PermissionsScreen` — solo los 2 obligatorios)**:
  - Invertir jerarquía: **título = para qué sirve en humano**, cuerpo = instrucción corta de 1 línea + pista visual (`[ícono] Páramo   [●]`) en lugar de bloques largos de texto.
  - **Paso 1 de 2 — Acceso de uso**:
    - Título: *"Notar cuando abres una app"*
    - Instrucción: *"En la siguiente pantalla, activa el interruptor y vuelve a Páramo."* (No toca buscar en lista.)
  - **Paso 2 de 2 — Mostrar sobre otras apps**:
    - Título: *"Mostrar la pausa encima"*
    - Instrucción: *"Verás todas tus apps. Busca **Páramo** (no tus redes), activa el interruptor y vuelve a Páramo."*
  - Si el usuario vuelve sin haber activado el permiso, mostrar recordatorio amable y breve.
  - **Notificaciones** y **Alarmas exactas** salen del onboarding y pasan a ser sugerencias opcionales visibles en `HomeScreen` y `SettingsScreen`.

- **Elegir apps (`AppSelectionScreen` en modo onboarding)**:
  - Encabezado con aire (sin AppBar apretado):
    - Título: *"¿En qué apps quieres pausar?"*
    - Subtítulo: *"Empieza con 1 o 2 que abras en piloto automático. Luego puedes cambiarlas."*
  - Opcional: mostrar arriba una sección breve de sugerencias rápidas si están instaladas (Instagram, TikTok, YouTube, X, Reddit, Facebook).
  - Al confirmar al menos 1 app, guarda con defaults sanos (`delay_seconds = 5`, `time_limit_options = [2, 5, 10]`, `is_monitoring = true`), arranca el monitoreo y avanza a la pantalla `¡Listo!`.

- **Pantalla de cierre (`¡Listo!`)**:
  - Mismo estilo respirable con halo.
  - Título: *"Todo listo."*
  - Subtítulo concreto usando el nombre de la primera app elegida: *"Ya puedes salir de Páramo. La próxima vez que abras **Instagram**, verás una pausa de 5 segundos."* (o fallback genérico si aplica).
  - Acciones:
    - Principal: **`Probar una pausa ahora`** — dispara una vista previa interactiva de 5 segundos ahí mismo para sentir el respiro y entender los botones `2 / 5 / 10 min` sin manual.
    - Secundaria: **`Ir al inicio`** (lleva a `HomeScreen` y marca onboarding completado).

### 2. `HomeScreen`
- Mantener el foco en lo esencial: estado (`Pausas activas` / `Desactivadas`), resumen de hoy y apps elegidas.
- **Tarjeta/banner discreto de permisos opcionales**: mientras falte `Notificaciones` o `Alarmas exactas`, mostrar un aviso suave y descartable en Home (con botón rápido para activar cada uno y una línea explicando qué mejora: contador en barra de estado / aviso exacto al segundo). Desaparece al activarlos o descartarlo, y siempre queda accesible en `Ajustes → Avanzado`.

### 3. `SettingsScreen`
- **Agregar `Apps elegidas` al inicio de Ajustes**: fila limpia con resumen corto (ej. `Instagram, YouTube y 1 más` o `3 apps`) y chevron `>` hacia `AppSelectionScreen` (guardando cambios al volver).
- **Sección principal**:
  - `Apps elegidas`
  - Apariencia (`Sistema` / `Claro` / `Oscuro`)
  - Duración de la pausa
  - Opciones al entrar (`2, 5, 10 min`)
- **Personalización (plegable)**: color de pantalla de pausa + preview + mensajes.
- **Avanzado (plegable)**:
  - Renombrar *"Pausar al salir de la app"* para no confundir con la pausa/respiro:
    - Título: **`Congelar el tiempo al salir`** (alternativa: **`Conservar minutos al salir`**)
    - Descripción: *"Si cambias de app o bloqueas la pantalla, el temporizador se detiene y continúa cuando vuelvas."*
  - Permisos opcionales (`Notificaciones` y `Alarmas exactas`).
  - Borrar estadísticas.
  - Nota de convivencia con Bienestar Digital.

### 4. Claridad de copy (ES / EN / PT)
- Actualizar `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb` y `lib/l10n/app_pt.arb` y correr `flutter gen-l10n`.
- Lenguaje directo, calmado y humano; sin jerga técnica ni bloques largos.

## Archivos a modificar al implementar

- `lib/main.dart` — incluir paso puente y pantalla `¡Listo!` en el flujo de onboarding (respetando usuarios existentes que van directo a `HomeScreen`).
- `lib/screens/intro_screen.dart` — simplificar portada a respiro + título + 1 línea + CTA; agregar paso puente previo a permisos (o separarlo en widget/pantalla dedicada).
- `lib/screens/permissions_screen.dart` — limitar onboarding a los 2 permisos obligatorios, invertir jerarquía a *para qué*, pista visual con **Páramo** en negrita y corregir copy del paso 1 (sin "buscar", solo activar y volver) y paso 2 (buscar Páramo, activar y volver).
- `lib/screens/app_selection_screen.dart` — encabezado con aire en modo onboarding y sección opcional de apps frecuentes arriba.
- `lib/screens/onboarding_done_screen.dart` (nuevo) — pantalla `¡Listo!` con nombre de app elegida y acción `Probar una pausa ahora` + `Ir al inicio`.
- `lib/screens/home_screen.dart` — agregar banner/tarjeta discreta y descartable para permisos opcionales faltantes (`Notificaciones` / `Alarmas exactas`) y reflejar cambios de apps desde `SettingsScreen`.
- `lib/screens/settings_screen.dart` — agregar fila `Apps elegidas` y renombrar `pauseTimerOnLeave` a `Congelar el tiempo al salir`.
- `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb`, `lib/l10n/app_pt.arb` + `flutter gen-l10n`.

## Checklist de verificación al implementar

- [ ] Flujo limpio: `Portada` → `Puente` → `Permiso 1` → `Permiso 2` → `Elegir apps` → `¡Listo!` → `Home` activo.
- [ ] Banner de permisos opcionales aparece en `Home` si faltan `Notificaciones` o `Alarmas exactas`, permite activarlos y desaparece al otorgarlos o descartarlo.
- [ ] `Apps elegidas` editable tanto desde `Home` como desde `Ajustes`, manteniéndose sincronizadas.
- [ ] Usuario existente con permisos + apps configuradas entra directo a `Home`.
- [ ] Copy actualizado y verificado en ES, EN y PT (`flutter gen-l10n` + `flutter analyze`).

## Ronda 2 — Feedback tras pruebas en Motorola y Pixel

Contexto: en ambos dispositivos el **paso 1** (`Acceso de uso`) cae directo al interruptor; el **paso 2** (`Mostrar sobre otras apps`) abre una lista de apps donde toca seleccionar **Páramo** y luego activar el interruptor.

- [x] **Transiciones suaves**: agregar `AnimatedSwitcher` (fade + slide horizontal sutil, ~250 ms) entre pantallas de onboarding en `lib/main.dart` y entre pasos dentro de `PermissionsScreen`.
- [x] **Diferenciar paso 1 y paso 2 de permisos**:
  - Confirmación breve (~750 ms con check) al completar el paso 1 antes de pasar al paso 2.
  - Ancla visual del paso 1 completado (`✓ Notar cuando abres una app`) en la parte superior del paso 2.
  - Guías visuales distintas por paso en `PermissionsScreen`.
- [x] **Corregir paso 2 (lista → seleccionar → toggle) y agregar paso visual de regreso**:
  - Copy explícito en ambos pasos indicando regresar a Páramo (yendo atrás) para seguir.
  - Paso 1 (`Acceso de uso`): mini guía de 2 etapas (`1. Activa el interruptor` → `2. Regresa a Páramo` con chip `← Atrás → Páramo`).
  - Paso 2 (`Mostrar sobre otras apps`): mini guía de 3 etapas (lista con filas atenuadas + fila **Páramo** con `>` → interruptor encendido → chip `← Atrás → Páramo`).
- [x] **Simplificar `OnboardingDoneScreen`**:
  - Quitar la vista previa interactiva (`Probar una pausa ahora`) porque resultaba confusa frente a la app ya activa.
  - Instruir directo a salir de Páramo y abrir `{appName}` para probar la primera pausa real, con **`Ir al inicio`** como único CTA principal.
- [x] **Permisos opcionales**: mantenerlos **fuera** del onboarding (banner descartable en `HomeScreen` + `SettingsScreen` → Avanzado) para evitar fatiga de permisos.
