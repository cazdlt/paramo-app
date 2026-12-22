import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Páramo'**
  String get appName;

  /// No description provided for @defaultMindfulMessage.
  ///
  /// In en, this message translates to:
  /// **'Take a moment to breathe and be present.'**
  String get defaultMindfulMessage;

  /// No description provided for @defaultTimeExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your mindful time is complete. How much more time would you like?'**
  String get defaultTimeExpiredMessage;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @adjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjust;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @saveCount.
  ///
  /// In en, this message translates to:
  /// **'Save ({count})'**
  String saveCount(int count);

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @continueWithoutOptional.
  ///
  /// In en, this message translates to:
  /// **'Continue without optional'**
  String get continueWithoutOptional;

  /// No description provided for @homeWatchingApps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Watching 1 app quietly} other{Watching {count} apps quietly}}'**
  String homeWatchingApps(int count);

  /// No description provided for @homeChooseAppsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose apps to take a breath before opening'**
  String get homeChooseAppsSubtitle;

  /// No description provided for @homeReadyForApps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Ready for 1 app} other{Ready for {count} apps}}'**
  String homeReadyForApps(int count);

  /// No description provided for @homeMonitoringActive.
  ///
  /// In en, this message translates to:
  /// **'Monitoring active'**
  String get homeMonitoringActive;

  /// No description provided for @homeMonitoringOff.
  ///
  /// In en, this message translates to:
  /// **'Monitoring off'**
  String get homeMonitoringOff;

  /// No description provided for @homeStopMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Stop monitoring'**
  String get homeStopMonitoring;

  /// No description provided for @homeStartMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Start monitoring'**
  String get homeStartMonitoring;

  /// No description provided for @homeMonitoredApps.
  ///
  /// In en, this message translates to:
  /// **'Monitored apps'**
  String get homeMonitoredApps;

  /// No description provided for @homeNoAppsSelected.
  ///
  /// In en, this message translates to:
  /// **'No apps selected yet'**
  String get homeNoAppsSelected;

  /// No description provided for @homeNoAppsSelectedHint.
  ///
  /// In en, this message translates to:
  /// **'Tap here to choose the apps you want a moment before opening.'**
  String get homeNoAppsSelectedHint;

  /// No description provided for @homeBreathingScreen.
  ///
  /// In en, this message translates to:
  /// **'Breathing screen'**
  String get homeBreathingScreen;

  /// No description provided for @homeNoLimits.
  ///
  /// In en, this message translates to:
  /// **'No limits'**
  String get homeNoLimits;

  /// No description provided for @homeLimitsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{options} min'**
  String homeLimitsMinutes(String options);

  /// No description provided for @homeBreathDuration.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second breath} other{{seconds} seconds breath}}'**
  String homeBreathDuration(int seconds);

  /// No description provided for @homeSelectAtLeastOneApp.
  ///
  /// In en, this message translates to:
  /// **'Select at least one app first'**
  String get homeSelectAtLeastOneApp;

  /// No description provided for @homeDelayRangeError.
  ///
  /// In en, this message translates to:
  /// **'Delay must be between 1 and 30 seconds'**
  String get homeDelayRangeError;

  /// No description provided for @homeStartMonitoringError.
  ///
  /// In en, this message translates to:
  /// **'Could not start monitoring. Check permissions and try again.'**
  String get homeStartMonitoringError;

  /// No description provided for @homeMindfulPauseActive.
  ///
  /// In en, this message translates to:
  /// **'Mindful pause active'**
  String get homeMindfulPauseActive;

  /// No description provided for @homeMindfulPausePaused.
  ///
  /// In en, this message translates to:
  /// **'Mindful pause paused'**
  String get homeMindfulPausePaused;

  /// No description provided for @homeNoAttemptsYet.
  ///
  /// In en, this message translates to:
  /// **'No attempts yet'**
  String get homeNoAttemptsYet;

  /// No description provided for @homePercentOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {total}'**
  String homePercentOfTotal(int percent, int total);

  /// No description provided for @homeEntriesAvoided.
  ///
  /// In en, this message translates to:
  /// **'Entries avoided'**
  String get homeEntriesAvoided;

  /// No description provided for @homeMindfulTime.
  ///
  /// In en, this message translates to:
  /// **'Mindful time'**
  String get homeMindfulTime;

  /// No description provided for @homeInBreathTimeToday.
  ///
  /// In en, this message translates to:
  /// **'In breath time today'**
  String get homeInBreathTimeToday;

  /// No description provided for @introEyebrow.
  ///
  /// In en, this message translates to:
  /// **'HOW PÁRAMO WORKS'**
  String get introEyebrow;

  /// No description provided for @introTitle.
  ///
  /// In en, this message translates to:
  /// **'A quiet pause before the scroll.'**
  String get introTitle;

  /// No description provided for @introSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything runs locally on your phone. No accounts, no tracking, no hard lockouts.'**
  String get introSubtitle;

  /// No description provided for @introStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Pick apps that pull you in'**
  String get introStep1Title;

  /// No description provided for @introStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Choose the social, video, or news apps you want to open with intention.'**
  String get introStep1Desc;

  /// No description provided for @introStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Take a short breath'**
  String get introStep2Title;

  /// No description provided for @introStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'A brief breathing screen appears first to interrupt autopilot.'**
  String get introStep2Desc;

  /// No description provided for @introStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Decide your time'**
  String get introStep3Title;

  /// No description provided for @introStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Step away or set a quick session limit with a gentle reminder when time is up.'**
  String get introStep3Desc;

  /// No description provided for @introChooseApps.
  ///
  /// In en, this message translates to:
  /// **'Choose apps to monitor'**
  String get introChooseApps;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get introSkip;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Páramo'**
  String get permissionsTitle;

  /// No description provided for @permissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the two required permissions to start using Páramo. The two optional ones are recommended for the best experience, and you can skip them anytime.'**
  String get permissionsSubtitle;

  /// No description provided for @permissionsRequiredProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of 2 required ready'**
  String permissionsRequiredProgress(int count);

  /// No description provided for @permissionsRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get permissionsRequired;

  /// No description provided for @permissionsRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended (optional)'**
  String get permissionsRecommended;

  /// No description provided for @permissionsUsageAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage Access'**
  String get permissionsUsageAccessTitle;

  /// No description provided for @permissionsUsageAccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Detects when you open selected apps so your breathing screen can appear.'**
  String get permissionsUsageAccessDesc;

  /// No description provided for @permissionsUsageAccessHint.
  ///
  /// In en, this message translates to:
  /// **'Find Páramo in the list and turn on Allow usage tracking.'**
  String get permissionsUsageAccessHint;

  /// No description provided for @permissionsOverlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Display Over Other Apps'**
  String get permissionsOverlayTitle;

  /// No description provided for @permissionsOverlayDesc.
  ///
  /// In en, this message translates to:
  /// **'Shows the breathing screen before a monitored app opens.'**
  String get permissionsOverlayDesc;

  /// No description provided for @permissionsOverlayRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Display over other apps is required to show pauses'**
  String get permissionsOverlayRequiredError;

  /// No description provided for @permissionsNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionsNotificationsTitle;

  /// No description provided for @permissionsNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Shows your remaining session time in the status bar.'**
  String get permissionsNotificationsDesc;

  /// No description provided for @permissionsNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'If skipped, monitoring still runs normally without the countdown notification.'**
  String get permissionsNotificationsHint;

  /// No description provided for @permissionsExactAlarmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exact Alarms'**
  String get permissionsExactAlarmsTitle;

  /// No description provided for @permissionsExactAlarmsDesc.
  ///
  /// In en, this message translates to:
  /// **'Triggers your time limit reminder at the exact second your session ends.'**
  String get permissionsExactAlarmsDesc;

  /// No description provided for @permissionsExactAlarmsHint.
  ///
  /// In en, this message translates to:
  /// **'If skipped, reminders still work, though they may arrive a little late when your phone is resting.'**
  String get permissionsExactAlarmsHint;

  /// No description provided for @permissionsUsageAccessError.
  ///
  /// In en, this message translates to:
  /// **'Error opening usage access settings: {error}'**
  String permissionsUsageAccessError(String error);

  /// No description provided for @appSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Select apps'**
  String get appSelectionTitle;

  /// No description provided for @appSelectionSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get appSelectionSearchHint;

  /// No description provided for @appSelectionNoAppsFound.
  ///
  /// In en, this message translates to:
  /// **'No apps found'**
  String get appSelectionNoAppsFound;

  /// No description provided for @appSelectionNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching apps'**
  String get appSelectionNoMatches;

  /// No description provided for @appSelectionLoadError.
  ///
  /// In en, this message translates to:
  /// **'Error loading apps: {error}'**
  String appSelectionLoadError(String error);

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsBreathDuration.
  ///
  /// In en, this message translates to:
  /// **'Breath duration'**
  String get settingsBreathDuration;

  /// No description provided for @settingsBreathingDelay.
  ///
  /// In en, this message translates to:
  /// **'Breathing delay'**
  String get settingsBreathingDelay;

  /// No description provided for @settingsSecondsValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second} other{{seconds} seconds}}'**
  String settingsSecondsValue(int seconds);

  /// No description provided for @settingsTimeLimitOptions.
  ///
  /// In en, this message translates to:
  /// **'Time limit options'**
  String get settingsTimeLimitOptions;

  /// No description provided for @settingsTimeLimitDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose up to 3 session durations shown after your breath.'**
  String get settingsTimeLimitDesc;

  /// No description provided for @settingsMaxOptionsError.
  ///
  /// In en, this message translates to:
  /// **'Maximum 3 options allowed'**
  String get settingsMaxOptionsError;

  /// No description provided for @settingsMinutesChip.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String settingsMinutesChip(int minutes);

  /// No description provided for @settingsScreenBackground.
  ///
  /// In en, this message translates to:
  /// **'Screen background'**
  String get settingsScreenBackground;

  /// No description provided for @settingsMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get settingsMessages;

  /// No description provided for @settingsBreathingMessage.
  ///
  /// In en, this message translates to:
  /// **'Breathing message'**
  String get settingsBreathingMessage;

  /// No description provided for @settingsTimeExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Time expired message'**
  String get settingsTimeExpiredMessage;

  /// No description provided for @settingsMindfulMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a mindful message'**
  String get settingsMindfulMessageRequired;

  /// No description provided for @settingsTimeExpiredMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a time expired message'**
  String get settingsTimeExpiredMessageRequired;

  /// No description provided for @settingsMinOneTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'Select at least one time limit option'**
  String get settingsMinOneTimeLimit;

  /// No description provided for @settingsAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get settingsAdvanced;

  /// No description provided for @settingsPauseOnLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause timer when leaving app'**
  String get settingsPauseOnLeaveTitle;

  /// No description provided for @settingsPauseOnLeaveDesc.
  ///
  /// In en, this message translates to:
  /// **'Freeze the countdown when you switch apps or lock your screen'**
  String get settingsPauseOnLeaveDesc;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsResetStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset statistics'**
  String get settingsResetStatsTitle;

  /// No description provided for @settingsResetStatsDesc.
  ///
  /// In en, this message translates to:
  /// **'Clear all recorded breaths and usage stats'**
  String get settingsResetStatsDesc;

  /// No description provided for @settingsResetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset statistics?'**
  String get settingsResetDialogTitle;

  /// No description provided for @settingsResetDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently clear all recorded breaths, avoided opens, and app usage history.'**
  String get settingsResetDialogBody;

  /// No description provided for @settingsStatsCleared.
  ///
  /// In en, this message translates to:
  /// **'Statistics cleared'**
  String get settingsStatsCleared;

  /// No description provided for @settingsStatsResetError.
  ///
  /// In en, this message translates to:
  /// **'Could not reset statistics'**
  String get settingsStatsResetError;

  /// No description provided for @settingsSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get settingsSaveChanges;

  /// No description provided for @settingsPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Before opening app'**
  String get settingsPreviewLabel;

  /// No description provided for @swatchDeepMoss.
  ///
  /// In en, this message translates to:
  /// **'Deep Moss'**
  String get swatchDeepMoss;

  /// No description provided for @swatchPineDusk.
  ///
  /// In en, this message translates to:
  /// **'Pine Dusk'**
  String get swatchPineDusk;

  /// No description provided for @swatchSlateMist.
  ///
  /// In en, this message translates to:
  /// **'Slate Mist'**
  String get swatchSlateMist;

  /// No description provided for @swatchWarmStone.
  ///
  /// In en, this message translates to:
  /// **'Warm Stone'**
  String get swatchWarmStone;

  /// No description provided for @swatchClayEarth.
  ///
  /// In en, this message translates to:
  /// **'Clay Earth'**
  String get swatchClayEarth;

  /// No description provided for @swatchNightIndigo.
  ///
  /// In en, this message translates to:
  /// **'Night Indigo'**
  String get swatchNightIndigo;

  /// No description provided for @swatchSoftMoss.
  ///
  /// In en, this message translates to:
  /// **'Soft Moss'**
  String get swatchSoftMoss;

  /// No description provided for @swatchCharcoal.
  ///
  /// In en, this message translates to:
  /// **'Charcoal'**
  String get swatchCharcoal;

  /// No description provided for @statsRangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statsRangeToday;

  /// No description provided for @statsRangeWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get statsRangeWeek;

  /// No description provided for @statsRangeMonth.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get statsRangeMonth;

  /// No description provided for @statsRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get statsRangeAll;

  /// No description provided for @statsSlotMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get statsSlotMorning;

  /// No description provided for @statsSlotAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get statsSlotAfternoon;

  /// No description provided for @statsSlotEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get statsSlotEvening;

  /// No description provided for @statsSlotNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get statsSlotNight;

  /// No description provided for @statsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Breathing moments, avoided opens, and monitored app usage will appear here.'**
  String get statsEmptyDesc;

  /// No description provided for @statsLimitRespect.
  ///
  /// In en, this message translates to:
  /// **'Limit respect'**
  String get statsLimitRespect;

  /// No description provided for @statsPeakHours.
  ///
  /// In en, this message translates to:
  /// **'Peak hours'**
  String get statsPeakHours;

  /// No description provided for @statsByApp.
  ///
  /// In en, this message translates to:
  /// **'By app'**
  String get statsByApp;

  /// No description provided for @statsNoOpensAttempted.
  ///
  /// In en, this message translates to:
  /// **'No opens attempted'**
  String get statsNoOpensAttempted;

  /// No description provided for @statsPercentOfAttempts.
  ///
  /// In en, this message translates to:
  /// **'{attempts, plural, =1{{percent}% of 1 attempt} other{{percent}% of {attempts} attempts}}'**
  String statsPercentOfAttempts(int percent, int attempts);

  /// No description provided for @statsNoLimitsReached.
  ///
  /// In en, this message translates to:
  /// **'No limits reached'**
  String get statsNoLimitsReached;

  /// No description provided for @statsClosedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{closed} of {total} closed'**
  String statsClosedOfTotal(int closed, int total);

  /// No description provided for @statsInBreathingMoments.
  ///
  /// In en, this message translates to:
  /// **'In breathing moments'**
  String get statsInBreathingMoments;

  /// No description provided for @statsMonitoredAppTime.
  ///
  /// In en, this message translates to:
  /// **'Monitored app time'**
  String get statsMonitoredAppTime;

  /// No description provided for @statsActiveScreenTime.
  ///
  /// In en, this message translates to:
  /// **'Active screen time'**
  String get statsActiveScreenTime;

  /// No description provided for @statsLimitsRespected.
  ///
  /// In en, this message translates to:
  /// **'Limits respected'**
  String get statsLimitsRespected;

  /// No description provided for @statsClosedOnTime.
  ///
  /// In en, this message translates to:
  /// **'Closed on time'**
  String get statsClosedOnTime;

  /// No description provided for @statsExtended.
  ///
  /// In en, this message translates to:
  /// **'Extended'**
  String get statsExtended;

  /// No description provided for @statsMostAttemptsAround.
  ///
  /// In en, this message translates to:
  /// **'Most attempts around {hour}'**
  String statsMostAttemptsAround(String hour);

  /// No description provided for @statsSlotDetail.
  ///
  /// In en, this message translates to:
  /// **'{attempts} ({avoided} avoided)'**
  String statsSlotDetail(int attempts, int avoided);

  /// No description provided for @statsPercentAvoided.
  ///
  /// In en, this message translates to:
  /// **'{percent}% avoided'**
  String statsPercentAvoided(int percent);

  /// No description provided for @statsAppSummary.
  ///
  /// In en, this message translates to:
  /// **'{avoided}/{total} avoided  ·  {usage} used  ·  {pause} breathing'**
  String statsAppSummary(int avoided, int total, String usage, String pause);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
