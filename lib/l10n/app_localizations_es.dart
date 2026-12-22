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
      'Tómate un momento para respirar y estar presente.';

  @override
  String get defaultTimeExpiredMessage =>
      'Tu tiempo consciente terminó. ¿Cuánto tiempo más quieres?';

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
      other: 'Cuidando $count apps en silencio',
      one: 'Cuidando 1 app en silencio',
    );
    return '$_temp0';
  }

  @override
  String get homeChooseAppsSubtitle =>
      'Elige apps para respirar antes de abrirlas';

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
  String get homeMonitoringActive => 'Monitoreo activo';

  @override
  String get homeMonitoringOff => 'Monitoreo pausado';

  @override
  String get homeStopMonitoring => 'Detener monitoreo';

  @override
  String get homeStartMonitoring => 'Iniciar monitoreo';

  @override
  String get homeMonitoredApps => 'Apps monitoreadas';

  @override
  String get homeNoAppsSelected => 'Aún no hay apps seleccionadas';

  @override
  String get homeNoAppsSelectedHint =>
      'Toca aquí para elegir las apps en las que quieres hacer una pausa antes de abrir.';

  @override
  String get homeBreathingScreen => 'Pantalla de respiración';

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
      other: 'Respiración de $seconds segundos',
      one: 'Respiración de 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get homeSelectAtLeastOneApp => 'Primero selecciona al menos una app';

  @override
  String get homeDelayRangeError => 'La pausa debe ser entre 1 y 30 segundos';

  @override
  String get homeStartMonitoringError =>
      'No se pudo iniciar el monitoreo. Revisa los permisos e inténtalo de nuevo.';

  @override
  String get homeMindfulPauseActive => 'Pausa consciente activa';

  @override
  String get homeMindfulPausePaused => 'Pausa consciente detenida';

  @override
  String get homeNoAttemptsYet => 'Sin intentos aún';

  @override
  String homePercentOfTotal(int percent, int total) {
    return '$percent% de $total';
  }

  @override
  String get homeEntriesAvoided => 'Entradas evitadas';

  @override
  String get homeMindfulTime => 'Tiempo consciente';

  @override
  String get homeInBreathTimeToday => 'En respiración hoy';

  @override
  String get introEyebrow => 'CÓMO FUNCIONA PÁRAMO';

  @override
  String get introTitle => 'Una pausa tranquila antes de deslizar.';

  @override
  String get introSubtitle =>
      'Todo funciona localmente en tu teléfono. Sin cuentas, sin rastreo, sin bloqueos estrictos.';

  @override
  String get introStep1Title => 'Elige las apps que te atrapan';

  @override
  String get introStep1Desc =>
      'Selecciona las apps sociales, de video o noticias que quieres abrir con intención.';

  @override
  String get introStep2Title => 'Toma una breve respiración';

  @override
  String get introStep2Desc =>
      'Aparece primero una pantalla de respiración corta para interrumpir el piloto automático.';

  @override
  String get introStep3Title => 'Decide tu tiempo';

  @override
  String get introStep3Desc =>
      'Aléjate o fija un límite de sesión rápido con un recordatorio suave cuando termine.';

  @override
  String get introChooseApps => 'Elegir apps para monitorear';

  @override
  String get introSkip => 'Omitir por ahora';

  @override
  String get permissionsTitle => 'Bienvenido a Páramo';

  @override
  String get permissionsSubtitle =>
      'Activa los dos permisos obligatorios para empezar a usar Páramo. Los dos opcionales son recomendados para una mejor experiencia y puedes omitirlos cuando quieras.';

  @override
  String permissionsRequiredProgress(int count) {
    return '$count de 2 obligatorios listos';
  }

  @override
  String get permissionsRequired => 'Obligatorios';

  @override
  String get permissionsRecommended => 'Recomendados (opcionales)';

  @override
  String get permissionsUsageAccessTitle => 'Acceso de uso';

  @override
  String get permissionsUsageAccessDesc =>
      'Detecta cuando abres las apps seleccionadas para mostrar tu pantalla de respiración.';

  @override
  String get permissionsUsageAccessHint =>
      'Busca Páramo en la lista y activa Permitir acceso de uso.';

  @override
  String get permissionsOverlayTitle => 'Mostrar sobre otras apps';

  @override
  String get permissionsOverlayDesc =>
      'Muestra la pantalla de respiración antes de que se abra una app monitoreada.';

  @override
  String get permissionsOverlayRequiredError =>
      'El permiso para mostrar sobre otras apps es necesario para las pausas';

  @override
  String get permissionsNotificationsTitle => 'Notificaciones';

  @override
  String get permissionsNotificationsDesc =>
      'Muestra el tiempo restante de la sesión en la barra de estado.';

  @override
  String get permissionsNotificationsHint =>
      'Si lo omites, el monitoreo sigue funcionando sin la notificación de cuenta regresiva.';

  @override
  String get permissionsExactAlarmsTitle => 'Alarmas exactas';

  @override
  String get permissionsExactAlarmsDesc =>
      'Activa el recordatorio de límite de tiempo en el segundo exacto en que termina tu sesión.';

  @override
  String get permissionsExactAlarmsHint =>
      'Si lo omites, los recordatorios siguen funcionando, aunque podrían llegar un poco tarde en reposo.';

  @override
  String permissionsUsageAccessError(String error) {
    return 'Error al abrir los ajustes de acceso de uso: $error';
  }

  @override
  String get appSelectionTitle => 'Seleccionar apps';

  @override
  String get appSelectionSearchHint => 'Buscar apps';

  @override
  String get appSelectionNoAppsFound => 'No se encontraron apps';

  @override
  String get appSelectionNoMatches => 'No hay apps que coincidan';

  @override
  String appSelectionLoadError(String error) {
    return 'Error al cargar las apps: $error';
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
  String get settingsBreathDuration => 'Duración de la respiración';

  @override
  String get settingsBreathingDelay => 'Pausa de respiración';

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
  String get settingsTimeLimitOptions => 'Opciones de límite de tiempo';

  @override
  String get settingsTimeLimitDesc =>
      'Elige hasta 3 duraciones de sesión que se muestran después de respirar.';

  @override
  String get settingsMaxOptionsError => 'Se permiten máximo 3 opciones';

  @override
  String settingsMinutesChip(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsScreenBackground => 'Fondo de pantalla';

  @override
  String get settingsMessages => 'Mensajes';

  @override
  String get settingsBreathingMessage => 'Mensaje de respiración';

  @override
  String get settingsTimeExpiredMessage => 'Mensaje de tiempo terminado';

  @override
  String get settingsMindfulMessageRequired =>
      'Ingresa un mensaje de respiración';

  @override
  String get settingsTimeExpiredMessageRequired =>
      'Ingresa un mensaje de tiempo terminado';

  @override
  String get settingsMinOneTimeLimit =>
      'Selecciona al menos una opción de límite de tiempo';

  @override
  String get settingsAdvanced => 'Avanzado';

  @override
  String get settingsPauseOnLeaveTitle =>
      'Pausar temporizador al salir de la app';

  @override
  String get settingsPauseOnLeaveDesc =>
      'Detiene la cuenta regresiva al cambiar de app o bloquear la pantalla';

  @override
  String get settingsData => 'Datos';

  @override
  String get settingsResetStatsTitle => 'Restablecer estadísticas';

  @override
  String get settingsResetStatsDesc =>
      'Borra todas las respiraciones y estadísticas registradas';

  @override
  String get settingsResetDialogTitle => '¿Restablecer estadísticas?';

  @override
  String get settingsResetDialogBody =>
      'Esto borrará de forma permanente todas las respiraciones, aperturas evitadas e historial de uso.';

  @override
  String get settingsStatsCleared => 'Estadísticas borradas';

  @override
  String get settingsStatsResetError =>
      'No se pudieron restablecer las estadísticas';

  @override
  String get settingsSaveChanges => 'Guardar cambios';

  @override
  String get settingsPreviewLabel => 'Antes de abrir la app';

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
      'Aquí aparecerán tus momentos de respiración, aperturas evitadas y uso de apps monitoreadas.';

  @override
  String get statsLimitRespect => 'Respeto de límites';

  @override
  String get statsPeakHours => 'Horas pico';

  @override
  String get statsByApp => 'Por app';

  @override
  String get statsNoOpensAttempted => 'Sin intentos de apertura';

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
  String get statsInBreathingMoments => 'En momentos de respiración';

  @override
  String get statsMonitoredAppTime => 'Tiempo en apps monitoreadas';

  @override
  String get statsActiveScreenTime => 'Tiempo activo en pantalla';

  @override
  String get statsLimitsRespected => 'Límites respetados';

  @override
  String get statsClosedOnTime => 'Cerradas a tiempo';

  @override
  String get statsExtended => 'Extendidas';

  @override
  String statsMostAttemptsAround(String hour) {
    return 'Más intentos alrededor de las $hour';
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
    return '$avoided/$total evitadas  ·  $usage usada  ·  $pause respirando';
  }
}
