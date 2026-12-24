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
      'Pause for a breath. Do you really want to open this?';

  @override
  String get defaultTimeExpiredMessage =>
      'Time\'s up. Want to wrap up or add a few more minutes?';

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
      other: 'Active on $count apps',
      one: 'Active on 1 app',
    );
    return '$_temp0';
  }

  @override
  String get homeChooseAppsSubtitle =>
      'Pick the apps where you want a pause first';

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
  String get homeMonitoringActive => 'Pauses on';

  @override
  String get homeMonitoringOff => 'Pauses off';

  @override
  String get homeStopMonitoring => 'Turn off';

  @override
  String get homeStartMonitoring => 'Turn on pauses';

  @override
  String get homeMonitoredApps => 'Selected apps';

  @override
  String get homeNoAppsSelected => 'No apps selected yet';

  @override
  String get homeNoAppsSelectedHint =>
      'Tap here to pick the apps that should pause before opening.';

  @override
  String get homeBreathingScreen => 'Pause screen';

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
      other: '$seconds seconds pause',
      one: '1 second pause',
    );
    return '$_temp0';
  }

  @override
  String get homeSelectAtLeastOneApp => 'Pick at least one app first';

  @override
  String get homeDelayRangeError => 'Pause must be between 1 and 30 seconds';

  @override
  String get homeStartMonitoringError =>
      'Couldn\'t turn on pauses. Check your permissions and try again.';

  @override
  String get homeMindfulPauseActive => 'Pauses are on';

  @override
  String get homeMindfulPausePaused => 'Pauses are off';

  @override
  String get homeNoAttemptsYet => 'Nothing yet today';

  @override
  String homePercentOfTotal(int percent, int total) {
    return '$percent% of $total';
  }

  @override
  String get homeEntriesAvoided => 'Skipped opens';

  @override
  String get homeMindfulTime => 'Time paused';

  @override
  String get homeInBreathTimeToday => 'Before opening today';

  @override
  String get homeOptionalBannerTitle => 'Optional extras';

  @override
  String get homeOptionalBannerDismiss => 'Dismiss';

  @override
  String get homeOptionalNotificationsShort =>
      'Shows the countdown in the status bar';

  @override
  String get homeOptionalExactAlarmsShort =>
      'Exact-to-the-second time-up reminder';

  @override
  String get introEyebrow => 'HOW IT WORKS';

  @override
  String get introTitle => 'A breath before you open.';

  @override
  String get introSubtitle =>
      'No blocks. Just a brief pause before opening your apps.';

  @override
  String get introBridgeTitle => 'First, 2 quick permissions.';

  @override
  String get introBridgeSubtitle =>
      'Android needs them to notice when you open an app and show the pause. Everything stays on your phone.';

  @override
  String get introBridgeStepPermissions => 'Permissions';

  @override
  String get introBridgeStepApps => 'Your apps';

  @override
  String get introBridgeStepDone => 'Done';

  @override
  String get introStep1Title => 'Pick the apps that pull you in';

  @override
  String get introStep1Desc =>
      'Social, video, news — anything you tend to open without thinking.';

  @override
  String get introStep2Title => 'Pause for a few seconds';

  @override
  String get introStep2Desc =>
      'A short breathing screen pops up first, just enough to break autopilot.';

  @override
  String get introStep3Title => 'Decide how long to stay';

  @override
  String get introStep3Desc =>
      'Close it and move on, or set a quick time limit with a gentle nudge when it\'s up.';

  @override
  String get introChooseApps => 'Choose apps';

  @override
  String get introGetStarted => 'Get started';

  @override
  String get introSkip => 'Not now';

  @override
  String get permissionsTitle => 'Let\'s set up Páramo';

  @override
  String get permissionsSubtitle =>
      'Turn on the two required permissions to get started. The other two are optional — helpful, not required.';

  @override
  String permissionsRequiredProgress(int count) {
    return '$count of 2 ready';
  }

  @override
  String get permissionsRequired => 'Required';

  @override
  String get permissionsRecommended => 'Optional';

  @override
  String permissionsStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get permissionsRequiredBadge => 'Required';

  @override
  String get permissionsOptionalBadge => 'Optional';

  @override
  String get permissionsSkip => 'Skip';

  @override
  String get permissionsEnableAction => 'Open settings';

  @override
  String get permissionsGrantAction => 'Allow';

  @override
  String get permissionsUsageAccessTitle => 'Notice when you open an app';

  @override
  String get permissionsUsageAccessDesc =>
      'Android needs usage access so Páramo knows when to show the pause.';

  @override
  String get permissionsUsageAccessHint =>
      'On the next screen, turn on the switch and go back to Páramo (press Back) to continue.';

  @override
  String get permissionsUsageAccessStillOff =>
      'Not active yet. Turn on the switch and go back to Páramo (press Back) to continue.';

  @override
  String get permissionsOverlayTitle => 'Show the pause on top';

  @override
  String get permissionsOverlayDesc =>
      'Lets the pause appear right before your app opens.';

  @override
  String get permissionsOverlayHint =>
      'You\'ll see all your apps. Tap Páramo in the list (not your social apps), turn on the switch, and go back to Páramo (press Back) to continue.';

  @override
  String get permissionsOverlayHintBefore => 'You\'ll see all your apps. Tap ';

  @override
  String get permissionsOverlayHintAfter =>
      ' in the list (not your social apps), turn on the switch, and go back to Páramo (press Back) to continue.';

  @override
  String get permissionsOverlayStillOff =>
      'Not active yet. Tap Páramo in the list (not your social apps), turn on the switch, and go back to Páramo (press Back).';

  @override
  String get permissionsStep1Done => 'First permission ready';

  @override
  String get permissionsUsageAccessStep1Label => '1. Turn on the switch';

  @override
  String get permissionsUsageAccessStep2Label => '2. Go back to Páramo';

  @override
  String get permissionsOverlayStep1Label => '1. Tap Páramo in the list';

  @override
  String get permissionsOverlayStep2Label => '2. Turn on the switch';

  @override
  String get permissionsOverlayStep3Label => '3. Go back to Páramo';

  @override
  String get permissionsGoBackChip => 'Back';

  @override
  String get permissionsOverlayRequiredError =>
      'Needed to show the pause screen over other apps';

  @override
  String get permissionsNotificationsTitle => 'Notifications';

  @override
  String get permissionsNotificationsDesc =>
      'Shows how much time you have left in the status bar.';

  @override
  String get permissionsNotificationsHint =>
      'Skip this if you prefer — pauses still work, just without the countdown notification.';

  @override
  String get permissionsExactAlarmsTitle => 'Exact alarms';

  @override
  String get permissionsExactAlarmsDesc =>
      'Triggers your time-up reminder on the exact second.';

  @override
  String get permissionsExactAlarmsHint =>
      'If skipped, reminders still arrive — just occasionally a bit late while the phone rests.';

  @override
  String permissionsUsageAccessError(String error) {
    return 'Couldn\'t open usage access settings: $error';
  }

  @override
  String get appSelectionTitle => 'Choose apps';

  @override
  String get appSelectionOnboardingTitle => 'Which apps should pause?';

  @override
  String get appSelectionOnboardingSubtitle =>
      'Start with 1 or 2 you open on autopilot. You can change them later.';

  @override
  String get appSelectionSuggested => 'Popular picks';

  @override
  String get appSelectionAllApps => 'All apps';

  @override
  String appSelectionOnboardingCta(int count) {
    return 'Start pausing ($count)';
  }

  @override
  String get appSelectionOnboardingEmptyCta => 'Pick at least 1 app';

  @override
  String get appSelectionSearchHint => 'Search apps';

  @override
  String get appSelectionNoAppsFound => 'No apps found';

  @override
  String get appSelectionNoMatches => 'No matches';

  @override
  String appSelectionLoadError(String error) {
    return 'Couldn\'t load apps: $error';
  }

  @override
  String get doneTitle => 'All set.';

  @override
  String doneSubtitleWithApp(String appName) {
    return 'Leave Páramo and open $appName to try your first 5-second pause.';
  }

  @override
  String get doneSubtitleGeneric =>
      'Leave Páramo and open one of your chosen apps to try your first 5-second pause.';

  @override
  String get doneGoHome => 'Go to home';

  @override
  String get settingsSelectedApps => 'Selected apps';

  @override
  String get settingsSelectedAppsNone => 'None';

  @override
  String settingsSelectedAppsAndMore(String apps, int count) {
    return '$apps and $count more';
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
  String get settingsBreathDuration => 'Pause length';

  @override
  String get settingsBreathingDelay => 'Before opening';

  @override
  String get settingsBreathingDelayHint =>
      'How many seconds you wait before choosing whether to open the app.';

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
  String get settingsTimeLimitOptions => 'Options after pausing';

  @override
  String get settingsTimeLimitDesc =>
      'After each pause we\'ll ask how long you want to stay. These are the buttons that will appear (up to 3).';

  @override
  String get settingsMaxOptionsError => 'You can pick up to 3 options';

  @override
  String settingsMinutesChip(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsScreenBackground => 'Pause screen color';

  @override
  String get settingsMessages => 'Messages';

  @override
  String get settingsBreathingMessage => 'Pause message';

  @override
  String get settingsTimeExpiredMessage => 'Time\'s up message';

  @override
  String get settingsMindfulMessageRequired =>
      'Write a short message for the pause screen';

  @override
  String get settingsTimeExpiredMessageRequired =>
      'Write a message for when time runs out';

  @override
  String get settingsMinOneTimeLimit => 'Keep at least one time limit';

  @override
  String get settingsCustomization => 'Customization';

  @override
  String get settingsCustomizationDesc =>
      'Pause screen color, preview, and messages';

  @override
  String get settingsAdvanced => 'Advanced';

  @override
  String get settingsAdvancedDesc =>
      'Timer behavior, optional permissions, and data';

  @override
  String get settingsOptionalPermissions => 'Optional permissions';

  @override
  String get settingsDigitalWellbeingTitle =>
      'Works alongside Digital Wellbeing';

  @override
  String get settingsDigitalWellbeingDesc =>
      'Páramo doesn\'t block apps or replace Digital Wellbeing. If you already have a system limit there, that block still takes priority.';

  @override
  String get settingsPauseOnLeaveTitle => 'Freeze time when you leave';

  @override
  String get settingsPauseOnLeaveDesc =>
      'If you switch apps or lock your screen, the timer stops and resumes when you return.';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsResetStatsTitle => 'Clear stats';

  @override
  String get settingsResetStatsDesc =>
      'Deletes all recorded pauses and app usage';

  @override
  String get settingsResetDialogTitle => 'Clear all stats?';

  @override
  String get settingsResetDialogBody =>
      'This permanently deletes your pauses, skipped opens, and app usage history.';

  @override
  String get settingsStatsCleared => 'Stats cleared';

  @override
  String get settingsStatsResetError => 'Couldn\'t clear stats';

  @override
  String get settingsSaveChanges => 'Save changes';

  @override
  String get settingsPreviewLabel => 'Before opening an app';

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
      'Once you pause before opening an app, your numbers will show up here.';

  @override
  String get statsLimitRespect => 'Staying within limits';

  @override
  String get statsPeakHours => 'Busiest hours';

  @override
  String get statsByApp => 'By app';

  @override
  String get statsNoOpensAttempted => 'No opens yet';

  @override
  String statsPercentOfAttempts(int percent, int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '$percent% of $attempts opens',
      one: '$percent% of 1 open',
    );
    return '$_temp0';
  }

  @override
  String get statsNoLimitsReached => 'No limits hit yet';

  @override
  String statsClosedOfTotal(int closed, int total) {
    return '$closed of $total closed';
  }

  @override
  String get statsInBreathingMoments => 'Spent pausing';

  @override
  String get statsMonitoredAppTime => 'Time in those apps';

  @override
  String get statsActiveScreenTime => 'Active usage';

  @override
  String get statsLimitsRespected => 'Limits kept';

  @override
  String get statsClosedOnTime => 'Closed on time';

  @override
  String get statsExtended => 'Extended';

  @override
  String statsMostAttemptsAround(String hour) {
    return 'Peak around $hour';
  }

  @override
  String statsSlotDetail(int attempts, int avoided) {
    return '$attempts ($avoided skipped)';
  }

  @override
  String statsPercentAvoided(int percent) {
    return '$percent% skipped';
  }

  @override
  String statsAppSummary(int avoided, int total, String usage, String pause) {
    return '$avoided/$total skipped  ·  $usage used  ·  $pause paused';
  }
}
