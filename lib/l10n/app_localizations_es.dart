// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Páramo';

  @override
  String get defaultMindfulMessage =>
      'Haz una pausa y respira. ¿De verdad quieres entrar ahora?';

  @override
  String get defaultTimeExpiredMessage =>
      'Se acabó el tiempo. ¿Cerramos o sumas unos minutos más?';

  @override
  String get settings => 'Ajustes';

  @override
  String get stats => 'Estadísticas';

  @override
  String get today => 'Hoy';

  @override
  String get add => 'Agregar';

  @override
  String get edit => 'Editar';

  @override
  String get adjust => 'Ajustar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get reset => 'Restablecer';

  @override
  String get save => 'Guardar';

  @override
  String get saving => 'Guardando...';

  @override
  String saveCount(int count) {
    return 'Guardar ($count)';
  }

  @override
  String get clear => 'Limpiar';

  @override
  String get enable => 'Activar';

  @override
  String get ready => 'Listo';

  @override
  String get continueAction => 'Continuar';

  @override
  String get continueWithoutOptional => 'Continuar sin opcionales';

  @override
  String homeWatchingApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Activo en $count apps',
      one: 'Activo en 1 app',
    );
    return '$_temp0';
  }

  @override
  String get homeChooseAppsSubtitle =>
      'Elige en qué apps quieres pausar antes de entrar';

  @override
  String homeReadyForApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listo para $count apps',
      one: 'Listo para 1 app',
    );
    return '$_temp0';
  }

  @override
  String get homeMonitoringActive => 'Pausas activas';

  @override
  String get homeMonitoringOff => 'Pausas desactivadas';

  @override
  String get homeStopMonitoring => 'Desactivar';

  @override
  String get homeStartMonitoring => 'Activar pausas';

  @override
  String get homeMonitoredApps => 'Apps elegidas';

  @override
  String get homeNoAppsSelected => 'Aún no has elegido apps';

  @override
  String get homeNoAppsSelectedHint =>
      'Toca aquí para elegir en qué apps hacer una pausa antes de entrar.';

  @override
  String get homeBreathingScreen => 'Pantalla de pausa';

  @override
  String get homeNoLimits => 'Sin límites';

  @override
  String homeLimitsMinutes(String options) {
    return '$options min';
  }

  @override
  String homeBreathDuration(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Pausa de $seconds segundos',
      one: 'Pausa de 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get homeSelectAtLeastOneApp => 'Elige al menos una app primero';

  @override
  String get homeDelayRangeError => 'La pausa debe durar entre 1 y 30 segundos';

  @override
  String get homeStartMonitoringError =>
      'No se pudieron activar las pausas. Revisa los permisos e inténtalo de nuevo.';

  @override
  String get homeMindfulPauseActive => 'Pausas activadas';

  @override
  String get homeMindfulPausePaused => 'Pausas desactivadas';

  @override
  String get homeNoAttemptsYet => 'Sin intentos por hoy';

  @override
  String homePercentOfTotal(int percent, int total) {
    return '$percent% de $total';
  }

  @override
  String get homeEntriesAvoided => 'Aperturas evitadas';

  @override
  String get homeMindfulTime => 'Tiempo en pausa';

  @override
  String get homeInBreathTimeToday => 'Antes de abrir hoy';

  @override
  String get homeOptionalBannerTitle => 'Mejoras opcionales';

  @override
  String get homeOptionalBannerDismiss => 'Ocultar';

  @override
  String get homeOptionalNotificationsShort => 'Contador en la barra de estado';

  @override
  String get homeOptionalExactAlarmsShort => 'Aviso exacto al segundo';

  @override
  String get introEyebrow => 'CÓMO FUNCIONA';

  @override
  String get introTitle => 'Un respiro antes de entrar.';

  @override
  String get introSubtitle =>
      'Sin bloqueos. Solo una pausa breve antes de abrir tus apps.';

  @override
  String get introBridgeTitle => 'Primero, 2 permisos rápidos.';

  @override
  String get introBridgeSubtitle =>
      'Android los necesita para notar cuando abres una app y mostrarte la pausa. Todo queda en tu teléfono.';

  @override
  String get introBridgeStepPermissions => 'Permisos';

  @override
  String get introBridgeStepApps => 'Tus apps';

  @override
  String get introBridgeStepDone => 'Listo';

  @override
  String get introStep1Title => 'Elige las apps que más te atrapan';

  @override
  String get introStep1Desc =>
      'Redes, video o noticias: esas que sueles abrir casi por inercia.';

  @override
  String get introStep2Title => 'Pausa unos segundos';

  @override
  String get introStep2Desc =>
      'Antes de entrar aparece un respiro breve para cortar el piloto automático.';

  @override
  String get introStep3Title => 'Decide cuánto tiempo quedarte';

  @override
  String get introStep3Desc =>
      'Sal y sigue con tu día, o elige un límite corto con un aviso suave al terminar.';

  @override
  String get introChooseApps => 'Elegir apps';

  @override
  String get introGetStarted => 'Empezar';

  @override
  String get introSkip => 'Ahora no';

  @override
  String get permissionsTitle => 'Configuremos Páramo';

  @override
  String get permissionsSubtitle =>
      'Activa los dos permisos necesarios para empezar. Los otros dos son opcionales: ayudan, pero puedes saltarlos.';

  @override
  String permissionsRequiredProgress(int count) {
    return '$count de 2 listos';
  }

  @override
  String get permissionsRequired => 'Necesarios';

  @override
  String get permissionsRecommended => 'Opcionales';

  @override
  String permissionsStepProgress(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get permissionsRequiredBadge => 'Necesario';

  @override
  String get permissionsOptionalBadge => 'Opcional';

  @override
  String get permissionsSkip => 'Omitir';

  @override
  String get permissionsEnableAction => 'Ir a ajustes';

  @override
  String get permissionsGrantAction => 'Permitir';

  @override
  String get permissionsUsageAccessTitle => 'Notar cuando abres una app';

  @override
  String get permissionsUsageAccessDesc =>
      'Android pide acceso de uso para saber cuándo mostrarte la pausa.';

  @override
  String get permissionsUsageAccessHint =>
      'En la siguiente pantalla, activa el interruptor y regresa a Páramo (yendo atrás) para seguir.';

  @override
  String get permissionsUsageAccessStillOff =>
      'Aún no está activo. Activa el interruptor y regresa a Páramo (yendo atrás) para seguir.';

  @override
  String get permissionsOverlayTitle => 'Mostrar la pausa encima';

  @override
  String get permissionsOverlayDesc =>
      'Permite mostrar la pausa justo antes de que se abra tu app.';

  @override
  String get permissionsOverlayHint =>
      'Verás todas tus apps. Toca Páramo en la lista (no tus redes), activa el interruptor y regresa a Páramo (yendo atrás) para seguir.';

  @override
  String get permissionsOverlayHintBefore => 'Verás todas tus apps. Toca ';

  @override
  String get permissionsOverlayHintAfter =>
      ' en la lista (no tus redes), activa el interruptor y regresa a Páramo (yendo atrás) para seguir.';

  @override
  String get permissionsOverlayStillOff =>
      'Aún no está activo. Toca Páramo en la lista (no tus redes), activa el interruptor y regresa a Páramo (yendo atrás).';

  @override
  String get permissionsStep1Done => 'Listo, primer permiso activo';

  @override
  String get permissionsUsageAccessStep1Label => '1. Activa el interruptor';

  @override
  String get permissionsUsageAccessStep2Label => '2. Regresa a Páramo';

  @override
  String get permissionsOverlayStep1Label => '1. Toca Páramo en la lista';

  @override
  String get permissionsOverlayStep2Label => '2. Activa el interruptor';

  @override
  String get permissionsOverlayStep3Label => '3. Regresa a Páramo';

  @override
  String get permissionsGoBackChip => 'Atrás';

  @override
  String get permissionsOverlayRequiredError =>
      'Se necesita para mostrar la pausa sobre otras apps';

  @override
  String get permissionsNotificationsTitle => 'Notificaciones';

  @override
  String get permissionsNotificationsDesc =>
      'Muestra cuánto tiempo te queda en la barra de estado.';

  @override
  String get permissionsNotificationsHint =>
      'Si lo omites, las pausas igual funcionan, solo sin el contador en la notificación.';

  @override
  String get permissionsExactAlarmsTitle => 'Alarmas exactas';

  @override
  String get permissionsExactAlarmsDesc =>
      'Muestra el aviso cuando el tiempo llega a cero, al segundo.';

  @override
  String get permissionsExactAlarmsHint =>
      'Si lo omites, los avisos igual llegan, aunque a veces un poco tarde con el teléfono en reposo.';

  @override
  String permissionsUsageAccessError(String error) {
    return 'No se pudieron abrir los ajustes de acceso de uso: $error';
  }

  @override
  String get appSelectionTitle => 'Elegir apps';

  @override
  String get appSelectionOnboardingTitle => '¿En qué apps quieres pausar?';

  @override
  String get appSelectionOnboardingSubtitle =>
      'Empieza con 1 o 2 que abras en piloto automático. Luego puedes cambiarlas.';

  @override
  String get appSelectionSuggested => 'Sugerencias rápidas';

  @override
  String get appSelectionAllApps => 'Todas las apps';

  @override
  String appSelectionOnboardingCta(int count) {
    return 'Activar ($count)';
  }

  @override
  String get appSelectionOnboardingEmptyCta => 'Elige al menos 1 app';

  @override
  String get appSelectionSearchHint => 'Buscar apps';

  @override
  String get appSelectionNoAppsFound => 'No se encontraron apps';

  @override
  String get appSelectionNoMatches => 'Sin resultados';

  @override
  String appSelectionLoadError(String error) {
    return 'No se pudieron cargar las apps: $error';
  }

  @override
  String get doneTitle => 'Todo listo.';

  @override
  String doneSubtitleWithApp(String appName) {
    return 'Sal de Páramo y abre $appName para probar tu primera pausa de 5 segundos.';
  }

  @override
  String get doneSubtitleGeneric =>
      'Sal de Páramo y abre una de tus apps elegidas para probar tu primera pausa de 5 segundos.';

  @override
  String get doneGoHome => 'Ir al inicio';

  @override
  String get settingsSelectedApps => 'Apps elegidas';

  @override
  String get settingsSelectedAppsNone => 'Ninguna';

  @override
  String settingsSelectedAppsAndMore(String apps, int count) {
    return '$apps y $count más';
  }

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsBreathDuration => 'Duración de la pausa';

  @override
  String get settingsBreathingDelay => 'Antes de abrir';

  @override
  String get settingsBreathingDelayHint =>
      'Cuántos segundos esperas antes de que te pregunte si quieres entrar.';

  @override
  String settingsSecondsValue(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get settingsTimeLimitOptions => 'Opciones al entrar';

  @override
  String get settingsTimeLimitDesc =>
      'Después de cada pausa te preguntaremos cuánto tiempo quieres entrar. Estos son los botones que aparecerán (máximo 3).';

  @override
  String get settingsMaxOptionsError => 'Puedes elegir máximo 3 opciones';

  @override
  String settingsMinutesChip(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsScreenBackground => 'Color de la pausa';

  @override
  String get settingsMessages => 'Mensajes';

  @override
  String get settingsBreathingMessage => 'Mensaje de pausa';

  @override
  String get settingsTimeExpiredMessage => 'Mensaje al terminar';

  @override
  String get settingsMindfulMessageRequired =>
      'Escribe un mensaje para la pantalla de pausa';

  @override
  String get settingsTimeExpiredMessageRequired =>
      'Escribe un mensaje para cuando se acabe el tiempo';

  @override
  String get settingsMinOneTimeLimit => 'Deja al menos un límite de tiempo';

  @override
  String get settingsCustomization => 'Personalización';

  @override
  String get settingsCustomizationDesc =>
      'Color de la pantalla de pausa, vista previa y mensajes';

  @override
  String get settingsAdvanced => 'Avanzado';

  @override
  String get settingsAdvancedDesc =>
      'Comportamiento del contador, permisos opcionales y datos';

  @override
  String get settingsOptionalPermissions => 'Permisos opcionales';

  @override
  String get settingsDigitalWellbeingTitle =>
      'Convivencia con Bienestar Digital';

  @override
  String get settingsDigitalWellbeingDesc =>
      'Páramo no bloquea apps ni reemplaza Bienestar Digital. Si ya tienes un límite del sistema allí, ese bloqueo sigue mandando.';

  @override
  String get settingsPauseOnLeaveTitle => 'Congelar el tiempo al salir';

  @override
  String get settingsPauseOnLeaveDesc =>
      'Si cambias de app o bloqueas la pantalla, el temporizador se detiene y continúa cuando vuelvas.';

  @override
  String get settingsData => 'Datos';

  @override
  String get settingsResetStatsTitle => 'Borrar estadísticas';

  @override
  String get settingsResetStatsDesc =>
      'Elimina todas las pausas y tiempos registrados';

  @override
  String get settingsResetDialogTitle => '¿Borrar todas las estadísticas?';

  @override
  String get settingsResetDialogBody =>
      'Se borrarán de forma permanente tus pausas, aperturas evitadas e historial de uso.';

  @override
  String get settingsStatsCleared => 'Estadísticas borradas';

  @override
  String get settingsStatsResetError =>
      'No se pudieron borrar las estadísticas';

  @override
  String get settingsSaveChanges => 'Guardar cambios';

  @override
  String get settingsPreviewLabel => 'Antes de abrir una app';

  @override
  String get swatchDeepMoss => 'Musgo profundo';

  @override
  String get swatchPineDusk => 'Pino al anochecer';

  @override
  String get swatchSlateMist => 'Bruma pizarra';

  @override
  String get swatchWarmStone => 'Piedra cálida';

  @override
  String get swatchClayEarth => 'Tierra arcilla';

  @override
  String get swatchNightIndigo => 'Índigo nocturno';

  @override
  String get swatchSoftMoss => 'Musgo suave';

  @override
  String get swatchCharcoal => 'Carbón';

  @override
  String get statsRangeToday => 'Hoy';

  @override
  String get statsRangeWeek => '7 días';

  @override
  String get statsRangeMonth => '30 días';

  @override
  String get statsRangeAll => 'Todo';

  @override
  String get statsSlotMorning => 'Mañana';

  @override
  String get statsSlotAfternoon => 'Tarde';

  @override
  String get statsSlotEvening => 'Noche';

  @override
  String get statsSlotNight => 'Madrugada';

  @override
  String get statsEmptyTitle => 'Aún no hay actividad';

  @override
  String get statsEmptyDesc =>
      'Cuando hagas tus primeras pausas, aquí verás cómo te fue.';

  @override
  String get statsLimitRespect => 'Límites cumplidos';

  @override
  String get statsPeakHours => 'Horas con más intentos';

  @override
  String get statsByApp => 'Por app';

  @override
  String get statsNoOpensAttempted => 'Sin intentos aún';

  @override
  String statsPercentOfAttempts(int percent, int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$percent% de $attempts intentos',
      one: '$percent% de 1 intento',
    );
    return '$_temp0';
  }

  @override
  String get statsNoLimitsReached => 'Sin límites alcanzados';

  @override
  String statsClosedOfTotal(int closed, int total) {
    return '$closed de $total cerradas';
  }

  @override
  String get statsInBreathingMoments => 'En pausas';

  @override
  String get statsMonitoredAppTime => 'Tiempo en esas apps';

  @override
  String get statsActiveScreenTime => 'Uso activo';

  @override
  String get statsLimitsRespected => 'Límites cumplidos';

  @override
  String get statsClosedOnTime => 'Cerradas a tiempo';

  @override
  String get statsExtended => 'Extendidas';

  @override
  String statsMostAttemptsAround(String hour) {
    return 'Pico cerca de las $hour';
  }

  @override
  String statsSlotDetail(int attempts, int avoided) {
    return '$attempts ($avoided evitadas)';
  }

  @override
  String statsPercentAvoided(int percent) {
    return '$percent% evitadas';
  }

  @override
  String statsAppSummary(int avoided, int total, String usage, String pause) {
    return '$avoided/$total evitadas  ·  $usage de uso  ·  $pause en pausa';
  }
}
