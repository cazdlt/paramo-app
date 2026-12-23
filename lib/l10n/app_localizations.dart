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
  /// **'Pause for a breath. Do you really want to open this?'**
  String get defaultMindfulMessage;

  /// No description provided for @defaultTimeExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up. Want to wrap up or add a few more minutes?'**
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
  /// **'{count, plural, =1{Active on 1 app} other{Active on {count} apps}}'**
  String homeWatchingApps(int count);

  /// No description provided for @homeChooseAppsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the apps where you want a pause first'**
  String get homeChooseAppsSubtitle;

  /// No description provided for @homeReadyForApps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Ready for 1 app} other{Ready for {count} apps}}'**
  String homeReadyForApps(int count);

  /// No description provided for @homeMonitoringActive.
  ///
  /// In en, this message translates to:
  /// **'Pauses on'**
  String get homeMonitoringActive;

  /// No description provided for @homeMonitoringOff.
  ///
  /// In en, this message translates to:
  /// **'Pauses off'**
  String get homeMonitoringOff;

  /// No description provided for @homeStopMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get homeStopMonitoring;

  /// No description provided for @homeStartMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Turn on pauses'**
  String get homeStartMonitoring;

  /// No description provided for @homeMonitoredApps.
  ///
  /// In en, this message translates to:
  /// **'Selected apps'**
  String get homeMonitoredApps;

  /// No description provided for @homeNoAppsSelected.
  ///
  /// In en, this message translates to:
  /// **'No apps selected yet'**
  String get homeNoAppsSelected;

  /// No description provided for @homeNoAppsSelectedHint.
  ///
  /// In en, this message translates to:
  /// **'Tap here to pick the apps that should pause before opening.'**
  String get homeNoAppsSelectedHint;

  /// No description provided for @homeBreathingScreen.
  ///
  /// In en, this message translates to:
  /// **'Pause screen'**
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
  /// **'{seconds, plural, =1{1 second pause} other{{seconds} seconds pause}}'**
  String homeBreathDuration(int seconds);

  /// No description provided for @homeSelectAtLeastOneApp.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one app first'**
  String get homeSelectAtLeastOneApp;

  /// No description provided for @homeDelayRangeError.
  ///
  /// In en, this message translates to:
  /// **'Pause must be between 1 and 30 seconds'**
  String get homeDelayRangeError;

  /// No description provided for @homeStartMonitoringError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t turn on pauses. Check your permissions and try again.'**
  String get homeStartMonitoringError;

  /// No description provided for @homeMindfulPauseActive.
  ///
  /// In en, this message translates to:
  /// **'Pauses are on'**
  String get homeMindfulPauseActive;

  /// No description provided for @homeMindfulPausePaused.
  ///
  /// In en, this message translates to:
  /// **'Pauses are off'**
  String get homeMindfulPausePaused;

  /// No description provided for @homeNoAttemptsYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet today'**
  String get homeNoAttemptsYet;

  /// No description provided for @homePercentOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {total}'**
  String homePercentOfTotal(int percent, int total);

  /// No description provided for @homeEntriesAvoided.
  ///
  /// In en, this message translates to:
  /// **'Skipped opens'**
  String get homeEntriesAvoided;

  /// No description provided for @homeMindfulTime.
  ///
  /// In en, this message translates to:
  /// **'Time paused'**
  String get homeMindfulTime;

  /// No description provided for @homeInBreathTimeToday.
  ///
  /// In en, this message translates to:
  /// **'Before opening today'**
  String get homeInBreathTimeToday;

  /// No description provided for @homeOptionalBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Optional extras'**
  String get homeOptionalBannerTitle;

  /// No description provided for @homeOptionalBannerDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get homeOptionalBannerDismiss;

  /// No description provided for @homeOptionalNotificationsShort.
  ///
  /// In en, this message translates to:
  /// **'Shows the countdown in the status bar'**
  String get homeOptionalNotificationsShort;

  /// No description provided for @homeOptionalExactAlarmsShort.
  ///
  /// In en, this message translates to:
  /// **'Exact-to-the-second time-up reminder'**
  String get homeOptionalExactAlarmsShort;

  /// No description provided for @introEyebrow.
  ///
  /// In en, this message translates to:
  /// **'HOW IT WORKS'**
  String get introEyebrow;

  /// No description provided for @introTitle.
  ///
  /// In en, this message translates to:
  /// **'A breath before you open.'**
  String get introTitle;

  /// No description provided for @introSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No blocks. Just a brief pause before opening your apps.'**
  String get introSubtitle;

  /// No description provided for @introBridgeTitle.
  ///
  /// In en, this message translates to:
  /// **'First, 2 quick permissions.'**
  String get introBridgeTitle;

  /// No description provided for @introBridgeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Android needs them to notice when you open an app and show the pause. Everything stays on your phone.'**
  String get introBridgeSubtitle;

  /// No description provided for @introBridgeStepPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get introBridgeStepPermissions;

  /// No description provided for @introBridgeStepApps.
  ///
  /// In en, this message translates to:
  /// **'Your apps'**
  String get introBridgeStepApps;

  /// No description provided for @introBridgeStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get introBridgeStepDone;

  /// No description provided for @introStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Pick the apps that pull you in'**
  String get introStep1Title;

  /// No description provided for @introStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Social, video, news — anything you tend to open without thinking.'**
  String get introStep1Desc;

  /// No description provided for @introStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Pause for a few seconds'**
  String get introStep2Title;

  /// No description provided for @introStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'A short breathing screen pops up first, just enough to break autopilot.'**
  String get introStep2Desc;

  /// No description provided for @introStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Decide how long to stay'**
  String get introStep3Title;

  /// No description provided for @introStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Close it and move on, or set a quick time limit with a gentle nudge when it\'s up.'**
  String get introStep3Desc;

  /// No description provided for @introChooseApps.
  ///
  /// In en, this message translates to:
  /// **'Choose apps'**
  String get introChooseApps;

  /// No description provided for @introGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introGetStarted;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get introSkip;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up Páramo'**
  String get permissionsTitle;

  /// No description provided for @permissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on the two required permissions to get started. The other two are optional — helpful, not required.'**
  String get permissionsSubtitle;

  /// No description provided for @permissionsRequiredProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of 2 ready'**
  String permissionsRequiredProgress(int count);

  /// No description provided for @permissionsRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get permissionsRequired;

  /// No description provided for @permissionsRecommended.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get permissionsRecommended;

  /// No description provided for @permissionsStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String permissionsStepProgress(int current, int total);

  /// No description provided for @permissionsRequiredBadge.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get permissionsRequiredBadge;

  /// No description provided for @permissionsOptionalBadge.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get permissionsOptionalBadge;

  /// No description provided for @permissionsSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get permissionsSkip;

  /// No description provided for @permissionsEnableAction.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionsEnableAction;

  /// No description provided for @permissionsGrantAction.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get permissionsGrantAction;

  /// No description provided for @permissionsUsageAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice when you open an app'**
  String get permissionsUsageAccessTitle;

  /// No description provided for @permissionsUsageAccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Android needs usage access so Páramo knows when to show the pause.'**
  String get permissionsUsageAccessDesc;

  /// No description provided for @permissionsUsageAccessHint.
  ///
  /// In en, this message translates to:
  /// **'On the next screen, turn on the switch and go back to Páramo (press Back) to continue.'**
  String get permissionsUsageAccessHint;

  /// No description provided for @permissionsUsageAccessStillOff.
  ///
  /// In en, this message translates to:
  /// **'Not active yet. Turn on the switch and go back to Páramo (press Back) to continue.'**
  String get permissionsUsageAccessStillOff;

  /// No description provided for @permissionsOverlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Show the pause on top'**
  String get permissionsOverlayTitle;

  /// No description provided for @permissionsOverlayDesc.
  ///
  /// In en, this message translates to:
  /// **'Lets the pause appear right before your app opens.'**
  String get permissionsOverlayDesc;

  /// No description provided for @permissionsOverlayHint.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see all your apps. Tap Páramo in the list (not your social apps), turn on the switch, and go back to Páramo (press Back) to continue.'**
  String get permissionsOverlayHint;

  /// No description provided for @permissionsOverlayHintBefore.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see all your apps. Tap '**
  String get permissionsOverlayHintBefore;

  /// No description provided for @permissionsOverlayHintAfter.
  ///
  /// In en, this message translates to:
  /// **' in the list (not your social apps), turn on the switch, and go back to Páramo (press Back) to continue.'**
  String get permissionsOverlayHintAfter;

  /// No description provided for @permissionsOverlayStillOff.
  ///
  /// In en, this message translates to:
  /// **'Not active yet. Tap Páramo in the list (not your social apps), turn on the switch, and go back to Páramo (press Back).'**
  String get permissionsOverlayStillOff;

  /// No description provided for @permissionsStep1Done.
  ///
  /// In en, this message translates to:
  /// **'First permission ready'**
  String get permissionsStep1Done;

  /// No description provided for @permissionsUsageAccessStep1Label.
  ///
  /// In en, this message translates to:
  /// **'1. Turn on the switch'**
  String get permissionsUsageAccessStep1Label;

  /// No description provided for @permissionsUsageAccessStep2Label.
  ///
  /// In en, this message translates to:
  /// **'2. Go back to Páramo'**
  String get permissionsUsageAccessStep2Label;

  /// No description provided for @permissionsOverlayStep1Label.
  ///
  /// In en, this message translates to:
  /// **'1. Tap Páramo in the list'**
  String get permissionsOverlayStep1Label;

  /// No description provided for @permissionsOverlayStep2Label.
  ///
  /// In en, this message translates to:
  /// **'2. Turn on the switch'**
  String get permissionsOverlayStep2Label;

  /// No description provided for @permissionsOverlayStep3Label.
  ///
  /// In en, this message translates to:
  /// **'3. Go back to Páramo'**
  String get permissionsOverlayStep3Label;

  /// No description provided for @permissionsGoBackChip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get permissionsGoBackChip;

  /// No description provided for @permissionsOverlayRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Needed to show the pause screen over other apps'**
  String get permissionsOverlayRequiredError;

  /// No description provided for @permissionsNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionsNotificationsTitle;

  /// No description provided for @permissionsNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Shows how much time you have left in the status bar.'**
  String get permissionsNotificationsDesc;

  /// No description provided for @permissionsNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Skip this if you prefer — pauses still work, just without the countdown notification.'**
  String get permissionsNotificationsHint;

  /// No description provided for @permissionsExactAlarmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms'**
  String get permissionsExactAlarmsTitle;

  /// No description provided for @permissionsExactAlarmsDesc.
  ///
  /// In en, this message translates to:
  /// **'Triggers your time-up reminder on the exact second.'**
  String get permissionsExactAlarmsDesc;

  /// No description provided for @permissionsExactAlarmsHint.
  ///
  /// In en, this message translates to:
  /// **'If skipped, reminders still arrive — just occasionally a bit late while the phone rests.'**
  String get permissionsExactAlarmsHint;

  /// No description provided for @permissionsUsageAccessError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open usage access settings: {error}'**
  String permissionsUsageAccessError(String error);

  /// No description provided for @appSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose apps'**
  String get appSelectionTitle;

  /// No description provided for @appSelectionOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Which apps should pause?'**
  String get appSelectionOnboardingTitle;

  /// No description provided for @appSelectionOnboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start with 1 or 2 you open on autopilot. You can change them later.'**
  String get appSelectionOnboardingSubtitle;

  /// No description provided for @appSelectionSuggested.
  ///
  /// In en, this message translates to:
  /// **'Popular picks'**
  String get appSelectionSuggested;

  /// No description provided for @appSelectionAllApps.
  ///
  /// In en, this message translates to:
  /// **'All apps'**
  String get appSelectionAllApps;

  /// No description provided for @appSelectionOnboardingCta.
  ///
  /// In en, this message translates to:
  /// **'Start pausing ({count})'**
  String appSelectionOnboardingCta(int count);

  /// No description provided for @appSelectionOnboardingEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Pick at least 1 app'**
  String get appSelectionOnboardingEmptyCta;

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
  /// **'No matches'**
  String get appSelectionNoMatches;

  /// No description provided for @appSelectionLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load apps: {error}'**
  String appSelectionLoadError(String error);

  /// No description provided for @doneTitle.
  ///
  /// In en, this message translates to:
  /// **'All set.'**
  String get doneTitle;

  /// No description provided for @doneSubtitleWithApp.
  ///
  /// In en, this message translates to:
  /// **'Leave Páramo and open {appName} to try your first 5-second pause.'**
  String doneSubtitleWithApp(String appName);

  /// No description provided for @doneSubtitleGeneric.
  ///
  /// In en, this message translates to:
  /// **'Leave Páramo and open one of your chosen apps to try your first 5-second pause.'**
  String get doneSubtitleGeneric;

  /// No description provided for @doneGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get doneGoHome;

  /// No description provided for @settingsSelectedApps.
  ///
  /// In en, this message translates to:
  /// **'Selected apps'**
  String get settingsSelectedApps;

  /// No description provided for @settingsSelectedAppsNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsSelectedAppsNone;

  /// No description provided for @settingsSelectedAppsAndMore.
  ///
  /// In en, this message translates to:
  /// **'{apps} and {count} more'**
  String settingsSelectedAppsAndMore(String apps, int count);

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
  /// **'Pause length'**
  String get settingsBreathDuration;

  /// No description provided for @settingsBreathingDelay.
  ///
  /// In en, this message translates to:
  /// **'Before opening'**
  String get settingsBreathingDelay;

  /// No description provided for @settingsBreathingDelayHint.
  ///
  /// In en, this message translates to:
  /// **'How many seconds you wait before choosing whether to open the app.'**
  String get settingsBreathingDelayHint;

  /// No description provided for @settingsSecondsValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second} other{{seconds} seconds}}'**
  String settingsSecondsValue(int seconds);

  /// No description provided for @settingsTimeLimitOptions.
  ///
  /// In en, this message translates to:
  /// **'Options after pausing'**
  String get settingsTimeLimitOptions;

  /// No description provided for @settingsTimeLimitDesc.
  ///
  /// In en, this message translates to:
  /// **'After each pause we\'ll ask how long you want to stay. These are the buttons that will appear (up to 3).'**
  String get settingsTimeLimitDesc;

  /// No description provided for @settingsMaxOptionsError.
  ///
  /// In en, this message translates to:
  /// **'You can pick up to 3 options'**
  String get settingsMaxOptionsError;

  /// No description provided for @settingsMinutesChip.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String settingsMinutesChip(int minutes);

  /// No description provided for @settingsScreenBackground.
  ///
  /// In en, this message translates to:
  /// **'Pause screen color'**
  String get settingsScreenBackground;

  /// No description provided for @settingsMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get settingsMessages;

  /// No description provided for @settingsBreathingMessage.
  ///
  /// In en, this message translates to:
  /// **'Pause message'**
  String get settingsBreathingMessage;

  /// No description provided for @settingsTimeExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up message'**
  String get settingsTimeExpiredMessage;

  /// No description provided for @settingsMindfulMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a short message for the pause screen'**
  String get settingsMindfulMessageRequired;

  /// No description provided for @settingsTimeExpiredMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a message for when time runs out'**
  String get settingsTimeExpiredMessageRequired;

  /// No description provided for @settingsMinOneTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one time limit'**
  String get settingsMinOneTimeLimit;

  /// No description provided for @settingsCustomization.
  ///
  /// In en, this message translates to:
  /// **'Customization'**
  String get settingsCustomization;

  /// No description provided for @settingsCustomizationDesc.
  ///
  /// In en, this message translates to:
  /// **'Pause screen color, preview, and messages'**
  String get settingsCustomizationDesc;

  /// No description provided for @settingsAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get settingsAdvanced;

  /// No description provided for @settingsAdvancedDesc.
  ///
  /// In en, this message translates to:
  /// **'Timer behavior, optional permissions, and data'**
  String get settingsAdvancedDesc;

  /// No description provided for @settingsOptionalPermissions.
  ///
  /// In en, this message translates to:
  /// **'Optional permissions'**
  String get settingsOptionalPermissions;

  /// No description provided for @settingsDigitalWellbeingTitle.
  ///
  /// In en, this message translates to:
  /// **'Works alongside Digital Wellbeing'**
  String get settingsDigitalWellbeingTitle;

  /// No description provided for @settingsDigitalWellbeingDesc.
  ///
  /// In en, this message translates to:
  /// **'Páramo doesn\'t block apps or replace Digital Wellbeing. If you already have a system limit there, that block still takes priority.'**
  String get settingsDigitalWellbeingDesc;

  /// No description provided for @settingsPauseOnLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Freeze time when you leave'**
  String get settingsPauseOnLeaveTitle;

  /// No description provided for @settingsPauseOnLeaveDesc.
  ///
  /// In en, this message translates to:
  /// **'If you switch apps or lock your screen, the timer stops and resumes when you return.'**
  String get settingsPauseOnLeaveDesc;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsResetStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear stats'**
  String get settingsResetStatsTitle;

  /// No description provided for @settingsResetStatsDesc.
  ///
  /// In en, this message translates to:
  /// **'Deletes all recorded pauses and app usage'**
  String get settingsResetStatsDesc;

  /// No description provided for @settingsResetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all stats?'**
  String get settingsResetDialogTitle;

  /// No description provided for @settingsResetDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your pauses, skipped opens, and app usage history.'**
  String get settingsResetDialogBody;

  /// No description provided for @settingsStatsCleared.
  ///
  /// In en, this message translates to:
  /// **'Stats cleared'**
  String get settingsStatsCleared;

  /// No description provided for @settingsStatsResetError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t clear stats'**
  String get settingsStatsResetError;

  /// No description provided for @settingsSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get settingsSaveChanges;

  /// No description provided for @settingsPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Before opening an app'**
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
  /// **'Once you pause before opening an app, your numbers will show up here.'**
  String get statsEmptyDesc;

  /// No description provided for @statsLimitRespect.
  ///
  /// In en, this message translates to:
  /// **'Staying within limits'**
  String get statsLimitRespect;

  /// No description provided for @statsPeakHours.
  ///
  /// In en, this message translates to:
  /// **'Busiest hours'**
  String get statsPeakHours;

  /// No description provided for @statsByApp.
  ///
  /// In en, this message translates to:
  /// **'By app'**
  String get statsByApp;

  /// No description provided for @statsNoOpensAttempted.
  ///
  /// In en, this message translates to:
  /// **'No opens yet'**
  String get statsNoOpensAttempted;

  /// No description provided for @statsPercentOfAttempts.
  ///
  /// In en, this message translates to:
  /// **'{attempts, plural, =1{{percent}% of 1 open} other{{percent}% of {attempts} opens}}'**
  String statsPercentOfAttempts(int percent, int attempts);

  /// No description provided for @statsNoLimitsReached.
  ///
  /// In en, this message translates to:
  /// **'No limits hit yet'**
  String get statsNoLimitsReached;

  /// No description provided for @statsClosedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{closed} of {total} closed'**
  String statsClosedOfTotal(int closed, int total);

  /// No description provided for @statsInBreathingMoments.
  ///
  /// In en, this message translates to:
  /// **'Spent pausing'**
  String get statsInBreathingMoments;

  /// No description provided for @statsMonitoredAppTime.
  ///
  /// In en, this message translates to:
  /// **'Time in those apps'**
  String get statsMonitoredAppTime;

  /// No description provided for @statsActiveScreenTime.
  ///
  /// In en, this message translates to:
  /// **'Active usage'**
  String get statsActiveScreenTime;

  /// No description provided for @statsLimitsRespected.
  ///
  /// In en, this message translates to:
  /// **'Limits kept'**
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
  /// **'Peak around {hour}'**
  String statsMostAttemptsAround(String hour);

  /// No description provided for @statsSlotDetail.
  ///
  /// In en, this message translates to:
  /// **'{attempts} ({avoided} skipped)'**
  String statsSlotDetail(int attempts, int avoided);

  /// No description provided for @statsPercentAvoided.
  ///
  /// In en, this message translates to:
  /// **'{percent}% skipped'**
  String statsPercentAvoided(int percent);

  /// No description provided for @statsAppSummary.
  ///
  /// In en, this message translates to:
  /// **'{avoided}/{total} skipped  ·  {usage} used  ·  {pause} paused'**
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
