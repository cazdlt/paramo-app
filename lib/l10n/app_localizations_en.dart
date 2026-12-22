// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Páramo';

  @override
  String get defaultMindfulMessage =>
      'Take a moment to breathe and be present.';

  @override
  String get defaultTimeExpiredMessage =>
      'Your mindful time is complete. How much more time would you like?';

  @override
  String get settings => 'Settings';

  @override
  String get stats => 'Stats';

  @override
  String get today => 'Today';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get adjust => 'Adjust';

  @override
  String get cancel => 'Cancel';

  @override
  String get reset => 'Reset';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving...';

  @override
  String saveCount(int count) {
    return 'Save ($count)';
  }

  @override
  String get clear => 'Clear';

  @override
  String get enable => 'Enable';

  @override
  String get ready => 'Ready';

  @override
  String get continueAction => 'Continue';

  @override
  String get continueWithoutOptional => 'Continue without optional';

  @override
  String homeWatchingApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Watching $count apps quietly',
      one: 'Watching 1 app quietly',
    );
    return '$_temp0';
  }

  @override
  String get homeChooseAppsSubtitle =>
      'Choose apps to take a breath before opening';

  @override
  String homeReadyForApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ready for $count apps',
      one: 'Ready for 1 app',
    );
    return '$_temp0';
  }

  @override
  String get homeMonitoringActive => 'Monitoring active';

  @override
  String get homeMonitoringOff => 'Monitoring off';

  @override
  String get homeStopMonitoring => 'Stop monitoring';

  @override
  String get homeStartMonitoring => 'Start monitoring';

  @override
  String get homeMonitoredApps => 'Monitored apps';

  @override
  String get homeNoAppsSelected => 'No apps selected yet';

  @override
  String get homeNoAppsSelectedHint =>
      'Tap here to choose the apps you want a moment before opening.';

  @override
  String get homeBreathingScreen => 'Breathing screen';

  @override
  String get homeNoLimits => 'No limits';

  @override
  String homeLimitsMinutes(String options) {
    return '$options min';
  }

  @override
  String homeBreathDuration(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds breath',
      one: '1 second breath',
    );
    return '$_temp0';
  }

  @override
  String get homeSelectAtLeastOneApp => 'Select at least one app first';

  @override
  String get homeDelayRangeError => 'Delay must be between 1 and 30 seconds';

  @override
  String get homeStartMonitoringError =>
      'Could not start monitoring. Check permissions and try again.';

  @override
  String get homeMindfulPauseActive => 'Mindful pause active';

  @override
  String get homeMindfulPausePaused => 'Mindful pause paused';

  @override
  String get homeNoAttemptsYet => 'No attempts yet';

  @override
  String homePercentOfTotal(int percent, int total) {
    return '$percent% of $total';
  }

  @override
  String get homeEntriesAvoided => 'Entries avoided';

  @override
  String get homeMindfulTime => 'Mindful time';

  @override
  String get homeInBreathTimeToday => 'In breath time today';

  @override
  String get introEyebrow => 'HOW PÁRAMO WORKS';

  @override
  String get introTitle => 'A quiet pause before the scroll.';

  @override
  String get introSubtitle =>
      'Everything runs locally on your phone. No accounts, no tracking, no hard lockouts.';

  @override
  String get introStep1Title => 'Pick apps that pull you in';

  @override
  String get introStep1Desc =>
      'Choose the social, video, or news apps you want to open with intention.';

  @override
  String get introStep2Title => 'Take a short breath';

  @override
  String get introStep2Desc =>
      'A brief breathing screen appears first to interrupt autopilot.';

  @override
  String get introStep3Title => 'Decide your time';

  @override
  String get introStep3Desc =>
      'Step away or set a quick session limit with a gentle reminder when time is up.';

  @override
  String get introChooseApps => 'Choose apps to monitor';

  @override
  String get introSkip => 'Skip for now';

  @override
  String get permissionsTitle => 'Welcome to Páramo';

  @override
  String get permissionsSubtitle =>
      'Allow the two required permissions to start using Páramo. The two optional ones are recommended for the best experience, and you can skip them anytime.';

  @override
  String permissionsRequiredProgress(int count) {
    return '$count of 2 required ready';
  }

  @override
  String get permissionsRequired => 'Required';

  @override
  String get permissionsRecommended => 'Recommended (optional)';

  @override
  String get permissionsUsageAccessTitle => 'Usage Access';

  @override
  String get permissionsUsageAccessDesc =>
      'Detects when you open selected apps so your breathing screen can appear.';

  @override
  String get permissionsUsageAccessHint =>
      'Find Páramo in the list and turn on Allow usage tracking.';

  @override
  String get permissionsOverlayTitle => 'Display Over Other Apps';

  @override
  String get permissionsOverlayDesc =>
      'Shows the breathing screen before a monitored app opens.';

  @override
  String get permissionsOverlayRequiredError =>
      'Display over other apps is required to show pauses';

  @override
  String get permissionsNotificationsTitle => 'Notifications';

  @override
  String get permissionsNotificationsDesc =>
      'Shows your remaining session time in the status bar.';

  @override
  String get permissionsNotificationsHint =>
      'If skipped, monitoring still runs normally without the countdown notification.';

  @override
  String get permissionsExactAlarmsTitle => 'Exact Alarms';

  @override
  String get permissionsExactAlarmsDesc =>
      'Triggers your time limit reminder at the exact second your session ends.';

  @override
  String get permissionsExactAlarmsHint =>
      'If skipped, reminders still work, though they may arrive a little late when your phone is resting.';

  @override
  String permissionsUsageAccessError(String error) {
    return 'Error opening usage access settings: $error';
  }

  @override
  String get appSelectionTitle => 'Select apps';

  @override
  String get appSelectionSearchHint => 'Search apps';

  @override
  String get appSelectionNoAppsFound => 'No apps found';

  @override
  String get appSelectionNoMatches => 'No matching apps';

  @override
  String appSelectionLoadError(String error) {
    return 'Error loading apps: $error';
  }

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsBreathDuration => 'Breath duration';

  @override
  String get settingsBreathingDelay => 'Breathing delay';

  @override
  String settingsSecondsValue(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get settingsTimeLimitOptions => 'Time limit options';

  @override
  String get settingsTimeLimitDesc =>
      'Choose up to 3 session durations shown after your breath.';

  @override
  String get settingsMaxOptionsError => 'Maximum 3 options allowed';

  @override
  String settingsMinutesChip(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsScreenBackground => 'Screen background';

  @override
  String get settingsMessages => 'Messages';

  @override
  String get settingsBreathingMessage => 'Breathing message';

  @override
  String get settingsTimeExpiredMessage => 'Time expired message';

  @override
  String get settingsMindfulMessageRequired => 'Please enter a mindful message';

  @override
  String get settingsTimeExpiredMessageRequired =>
      'Please enter a time expired message';

  @override
  String get settingsMinOneTimeLimit => 'Select at least one time limit option';

  @override
  String get settingsAdvanced => 'Advanced';

  @override
  String get settingsPauseOnLeaveTitle => 'Pause timer when leaving app';

  @override
  String get settingsPauseOnLeaveDesc =>
      'Freeze the countdown when you switch apps or lock your screen';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsResetStatsTitle => 'Reset statistics';

  @override
  String get settingsResetStatsDesc =>
      'Clear all recorded breaths and usage stats';

  @override
  String get settingsResetDialogTitle => 'Reset statistics?';

  @override
  String get settingsResetDialogBody =>
      'This will permanently clear all recorded breaths, avoided opens, and app usage history.';

  @override
  String get settingsStatsCleared => 'Statistics cleared';

  @override
  String get settingsStatsResetError => 'Could not reset statistics';

  @override
  String get settingsSaveChanges => 'Save changes';

  @override
  String get settingsPreviewLabel => 'Before opening app';

  @override
  String get swatchDeepMoss => 'Deep Moss';

  @override
  String get swatchPineDusk => 'Pine Dusk';

  @override
  String get swatchSlateMist => 'Slate Mist';

  @override
  String get swatchWarmStone => 'Warm Stone';

  @override
  String get swatchClayEarth => 'Clay Earth';

  @override
  String get swatchNightIndigo => 'Night Indigo';

  @override
  String get swatchSoftMoss => 'Soft Moss';

  @override
  String get swatchCharcoal => 'Charcoal';

  @override
  String get statsRangeToday => 'Today';

  @override
  String get statsRangeWeek => '7 days';

  @override
  String get statsRangeMonth => '30 days';

  @override
  String get statsRangeAll => 'All time';

  @override
  String get statsSlotMorning => 'Morning';

  @override
  String get statsSlotAfternoon => 'Afternoon';

  @override
  String get statsSlotEvening => 'Evening';

  @override
  String get statsSlotNight => 'Night';

  @override
  String get statsEmptyTitle => 'No activity yet';

  @override
  String get statsEmptyDesc =>
      'Breathing moments, avoided opens, and monitored app usage will appear here.';

  @override
  String get statsLimitRespect => 'Limit respect';

  @override
  String get statsPeakHours => 'Peak hours';

  @override
  String get statsByApp => 'By app';

  @override
  String get statsNoOpensAttempted => 'No opens attempted';

  @override
  String statsPercentOfAttempts(int percent, int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$percent% of $attempts attempts',
      one: '$percent% of 1 attempt',
    );
    return '$_temp0';
  }

  @override
  String get statsNoLimitsReached => 'No limits reached';

  @override
  String statsClosedOfTotal(int closed, int total) {
    return '$closed of $total closed';
  }

  @override
  String get statsInBreathingMoments => 'In breathing moments';

  @override
  String get statsMonitoredAppTime => 'Monitored app time';

  @override
  String get statsActiveScreenTime => 'Active screen time';

  @override
  String get statsLimitsRespected => 'Limits respected';

  @override
  String get statsClosedOnTime => 'Closed on time';

  @override
  String get statsExtended => 'Extended';

  @override
  String statsMostAttemptsAround(String hour) {
    return 'Most attempts around $hour';
  }

  @override
  String statsSlotDetail(int attempts, int avoided) {
    return '$attempts ($avoided avoided)';
  }

  @override
  String statsPercentAvoided(int percent) {
    return '$percent% avoided';
  }

  @override
  String statsAppSummary(int avoided, int total, String usage, String pause) {
    return '$avoided/$total avoided  ·  $usage used  ·  $pause breathing';
  }
}
