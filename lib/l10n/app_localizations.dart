import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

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
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar Scheduler'**
  String get appTitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcome;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @createAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Create a new account!'**
  String get createAccountPrompt;

  /// No description provided for @alreadyHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccountPrompt;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountPrompt;

  /// No description provided for @signUpCompleteWelcome.
  ///
  /// In en, this message translates to:
  /// **'Sign up complete! Welcome!'**
  String get signUpCompleteWelcome;

  /// No description provided for @rememberEmail.
  ///
  /// In en, this message translates to:
  /// **'Remember email'**
  String get rememberEmail;

  /// No description provided for @autoLogin.
  ///
  /// In en, this message translates to:
  /// **'Auto login'**
  String get autoLogin;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @passwordLengthHint.
  ///
  /// In en, this message translates to:
  /// **'Password (6~12 characters)'**
  String get passwordLengthHint;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordHint;

  /// No description provided for @enterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password!'**
  String get enterPasswordHint;

  /// No description provided for @confirmPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordTitle;

  /// No description provided for @enterEmailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your e-mail!'**
  String get enterEmailError;

  /// No description provided for @invalidEmailFormatError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid e-mail format!'**
  String get invalidEmailFormatError;

  /// No description provided for @enterPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password!'**
  String get enterPasswordError;

  /// No description provided for @passwordLengthError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password 6~12 characters!'**
  String get passwordLengthError;

  /// No description provided for @confirmPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password!'**
  String get confirmPasswordError;

  /// No description provided for @passwordsDoNotMatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match!'**
  String get passwordsDoNotMatchError;

  /// No description provided for @incorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password!'**
  String get incorrectPassword;

  /// No description provided for @authInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password!'**
  String get authInvalidCredential;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered!'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak! (at least 6 characters)'**
  String get authWeakPassword;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format!'**
  String get authInvalidEmail;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed!'**
  String get googleSignInFailed;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'An unknown error has occurred!'**
  String get unknownError;

  /// No description provided for @authFailedWithCode.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed! ({code})'**
  String authFailedWithCode(String code);

  /// No description provided for @signUpFailedWithCode.
  ///
  /// In en, this message translates to:
  /// **'Sign up failed! ({code})'**
  String signUpFailedWithCode(String code);

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordContent.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address!\nWe will send you a password reset link!'**
  String get resetPasswordContent;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Link'**
  String get sendResetLink;

  /// No description provided for @resetPasswordSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent!\nCheck your inbox!'**
  String get resetPasswordSent;

  /// No description provided for @resetPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send reset email!\nPlease check your email address!'**
  String get resetPasswordFailed;

  /// No description provided for @appLockMenuOn.
  ///
  /// In en, this message translates to:
  /// **'App Lock: On'**
  String get appLockMenuOn;

  /// No description provided for @appLockMenuOff.
  ///
  /// In en, this message translates to:
  /// **'App Lock: Off'**
  String get appLockMenuOff;

  /// No description provided for @appLockEnableReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to enable app lock!'**
  String get appLockEnableReason;

  /// No description provided for @appLockDisableReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to disable app lock!'**
  String get appLockDisableReason;

  /// No description provided for @appLockAuthReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to access your schedules!'**
  String get appLockAuthReason;

  /// No description provided for @appLockEnabledInfo.
  ///
  /// In en, this message translates to:
  /// **'App lock has been enabled!'**
  String get appLockEnabledInfo;

  /// No description provided for @appLockDisabledInfo.
  ///
  /// In en, this message translates to:
  /// **'App lock has been disabled!'**
  String get appLockDisabledInfo;

  /// No description provided for @appLockNotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Lock Not Set'**
  String get appLockNotAvailableTitle;

  /// No description provided for @appLockNotAvailableContent.
  ///
  /// In en, this message translates to:
  /// **'No biometrics or device passcode is set on this device!\nPlease set up a screen lock in device settings first!'**
  String get appLockNotAvailableContent;

  /// No description provided for @appLockScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'App is Locked!'**
  String get appLockScreenTitle;

  /// No description provided for @appLockUnlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlockButton;

  /// No description provided for @accountTooltip.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTooltip;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language: English'**
  String get languageLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Theme: System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Theme: Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Theme: Dark'**
  String get themeDark;

  /// No description provided for @completionBadgeOn.
  ///
  /// In en, this message translates to:
  /// **'Completion Badge: On'**
  String get completionBadgeOn;

  /// No description provided for @completionBadgeOff.
  ///
  /// In en, this message translates to:
  /// **'Completion Badge: Off'**
  String get completionBadgeOff;

  /// No description provided for @weekStartDay.
  ///
  /// In en, this message translates to:
  /// **'Start week on'**
  String get weekStartDay;

  /// No description provided for @weekStartSunday.
  ///
  /// In en, this message translates to:
  /// **'Start week on: Sun'**
  String get weekStartSunday;

  /// No description provided for @weekStartMonday.
  ///
  /// In en, this message translates to:
  /// **'Start week on: Mon'**
  String get weekStartMonday;

  /// No description provided for @briefingMenuOff.
  ///
  /// In en, this message translates to:
  /// **'Daily Briefing: OFF'**
  String get briefingMenuOff;

  /// No description provided for @briefingMenuOn.
  ///
  /// In en, this message translates to:
  /// **'Daily Briefing: {time}'**
  String briefingMenuOn(String time);

  /// No description provided for @defaultReminderMenu.
  ///
  /// In en, this message translates to:
  /// **'Default reminder: {value}'**
  String defaultReminderMenu(String value);

  /// No description provided for @defaultReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Reminder'**
  String get defaultReminderTitle;

  /// No description provided for @defaultReminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Default reminder set to {value}!'**
  String defaultReminderSaved(String value);

  /// No description provided for @widgetAllDay.
  ///
  /// In en, this message translates to:
  /// **'All-day'**
  String get widgetAllDay;

  /// No description provided for @widgetMoreCount.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String widgetMoreCount(int count);

  /// No description provided for @widgetScheduleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} schedules'**
  String widgetScheduleCount(int count);

  /// No description provided for @widgetNoTodaySchedules.
  ///
  /// In en, this message translates to:
  /// **'No schedules today!'**
  String get widgetNoTodaySchedules;

  /// No description provided for @widgetNoWeeklyLeft.
  ///
  /// In en, this message translates to:
  /// **'No schedules! (Sun-Wed)'**
  String get widgetNoWeeklyLeft;

  /// No description provided for @widgetNoWeeklyRight.
  ///
  /// In en, this message translates to:
  /// **'No schedules! (Thu-Sat)'**
  String get widgetNoWeeklyRight;

  /// No description provided for @selectYearMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Year & Month'**
  String get selectYearMonthTitle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @monthView.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthView;

  /// No description provided for @weekView.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get weekView;

  /// No description provided for @timelineView.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineView;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listView;

  /// No description provided for @timelineAllDaySection.
  ///
  /// In en, this message translates to:
  /// **'All-day'**
  String get timelineAllDaySection;

  /// No description provided for @syncGoogleCalendarTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sync Google Calendar'**
  String get syncGoogleCalendarTooltip;

  /// No description provided for @ddayListTooltip.
  ///
  /// In en, this message translates to:
  /// **'D-Day schedules'**
  String get ddayListTooltip;

  /// No description provided for @ddayListTitle.
  ///
  /// In en, this message translates to:
  /// **'D-Day Schedules'**
  String get ddayListTitle;

  /// No description provided for @noDdaySchedules.
  ///
  /// In en, this message translates to:
  /// **'No D-Day schedules yet!\nTurn on \'D-Day Badge\' when adding a schedule!'**
  String get noDdaySchedules;

  /// No description provided for @ddayPastSection.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get ddayPastSection;

  /// No description provided for @googleCalendarSynced.
  ///
  /// In en, this message translates to:
  /// **'Google Calendar synced!'**
  String get googleCalendarSynced;

  /// No description provided for @statusAll.
  ///
  /// In en, this message translates to:
  /// **'All Status'**
  String get statusAll;

  /// No description provided for @statusIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get statusIncomplete;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @searchSchedulesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search schedules'**
  String get searchSchedulesTooltip;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by content, location, notes, or tasks...'**
  String get searchHint;

  /// No description provided for @searchResultsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} found'**
  String searchResultsFound(int count);

  /// No description provided for @searchEnterKeyword.
  ///
  /// In en, this message translates to:
  /// **'Enter a keyword or select a filter chip above!'**
  String get searchEnterKeyword;

  /// No description provided for @searchNoMatching.
  ///
  /// In en, this message translates to:
  /// **'No matching schedules found!'**
  String get searchNoMatching;

  /// No description provided for @scheduleCount.
  ///
  /// In en, this message translates to:
  /// **'Schedules: {count}'**
  String scheduleCount(int count);

  /// No description provided for @noSchedulesForDay.
  ///
  /// In en, this message translates to:
  /// **'No schedules for this day!'**
  String get noSchedulesForDay;

  /// No description provided for @noSchedulesForWeek.
  ///
  /// In en, this message translates to:
  /// **'No schedules for this week!'**
  String get noSchedulesForWeek;

  /// No description provided for @monthlyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} Report'**
  String monthlyReportTitle(String month);

  /// No description provided for @reportTotalSchedules.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get reportTotalSchedules;

  /// No description provided for @reportCompletedSchedules.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get reportCompletedSchedules;

  /// No description provided for @reportRemainingSchedules.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get reportRemainingSchedules;

  /// No description provided for @reportCategoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'By Category'**
  String get reportCategoryBreakdown;

  /// No description provided for @reportNoData.
  ///
  /// In en, this message translates to:
  /// **'No schedules in this month yet!'**
  String get reportNoData;

  /// No description provided for @saveTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save template'**
  String get saveTemplate;

  /// No description provided for @templateSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as template!'**
  String get templateSaved;

  /// No description provided for @templateApplied.
  ///
  /// In en, this message translates to:
  /// **'Template applied!'**
  String get templateApplied;

  /// No description provided for @deleteTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Template'**
  String get deleteTemplateTitle;

  /// No description provided for @deleteTemplateConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete template \'{title}\'?'**
  String deleteTemplateConfirm(String title);

  /// No description provided for @templateDeleted.
  ///
  /// In en, this message translates to:
  /// **'Template deleted!'**
  String get templateDeleted;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @tagPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get tagPurple;

  /// No description provided for @tagBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get tagBlue;

  /// No description provided for @tagMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get tagMint;

  /// No description provided for @tagCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get tagCoral;

  /// No description provided for @tagAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get tagAmber;

  /// No description provided for @daySchedulesCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied {count} schedules!'**
  String daySchedulesCopied(int count);

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Add Schedule'**
  String get quickAddTitle;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Tomorrow 3pm Dentist, Fri 19:30 Dinner'**
  String get quickAddHint;

  /// No description provided for @quickAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get quickAddButton;

  /// No description provided for @quickAddSuccess.
  ///
  /// In en, this message translates to:
  /// **'Schedule added!'**
  String get quickAddSuccess;

  /// No description provided for @startDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDateLabel;

  /// No description provided for @endDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDateLabel;

  /// No description provided for @startTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get startTimeLabel;

  /// No description provided for @endTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get endTimeLabel;

  /// No description provided for @scheduleConflictSingle.
  ///
  /// In en, this message translates to:
  /// **'Overlaps with \"{title}\" ({timeRange})!'**
  String scheduleConflictSingle(String title, String timeRange);

  /// No description provided for @scheduleConflictMultiple.
  ///
  /// In en, this message translates to:
  /// **'Overlaps with \"{title}\" and {count} more!'**
  String scheduleConflictMultiple(String title, int count);

  /// No description provided for @oclockSuffix.
  ///
  /// In en, this message translates to:
  /// **'o\'clock'**
  String get oclockSuffix;

  /// No description provided for @hourUnit.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hourUnit;

  /// No description provided for @minuteUnit.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get minuteUnit;

  /// No description provided for @allDayLabel.
  ///
  /// In en, this message translates to:
  /// **'All-day'**
  String get allDayLabel;

  /// No description provided for @allDayToggle.
  ///
  /// In en, this message translates to:
  /// **'All-day event'**
  String get allDayToggle;

  /// No description provided for @multiDayNextDayTime.
  ///
  /// In en, this message translates to:
  /// **'+{days}d'**
  String multiDayNextDayTime(int days);

  /// No description provided for @multiDayPrevDayTime.
  ///
  /// In en, this message translates to:
  /// **'Prev day'**
  String get multiDayPrevDayTime;

  /// No description provided for @multiDayOngoingLabel.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get multiDayOngoingLabel;

  /// No description provided for @contentLabel.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get contentLabel;

  /// No description provided for @enterContentError.
  ///
  /// In en, this message translates to:
  /// **'Please enter the content!'**
  String get enterContentError;

  /// No description provided for @endTimeAfterStartError.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time!'**
  String get endTimeAfterStartError;

  /// No description provided for @addLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Add location (Optional)'**
  String get addLocationHint;

  /// No description provided for @addMemoHint.
  ///
  /// In en, this message translates to:
  /// **'Add memo (Optional)'**
  String get addMemoHint;

  /// No description provided for @checklistLabel.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklistLabel;

  /// No description provided for @checklistHint.
  ///
  /// In en, this message translates to:
  /// **'Add a sub-task (Optional)'**
  String get checklistHint;

  /// No description provided for @checklistAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get checklistAddButton;

  /// No description provided for @ddayLabel.
  ///
  /// In en, this message translates to:
  /// **'D-Day Badge'**
  String get ddayLabel;

  /// No description provided for @ddaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show countdown badge on schedule card'**
  String get ddaySubtitle;

  /// No description provided for @savingSchedules.
  ///
  /// In en, this message translates to:
  /// **'Saving schedules...'**
  String get savingSchedules;

  /// No description provided for @duplicateSchedule.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicateSchedule;

  /// No description provided for @duplicateScheduleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Duplicate to another date'**
  String get duplicateScheduleTooltip;

  /// No description provided for @copyDaySchedulesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy all schedules to another date'**
  String get copyDaySchedulesTooltip;

  /// No description provided for @scheduleDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Schedule duplicated!'**
  String get scheduleDuplicated;

  /// No description provided for @copyScheduleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy schedule info'**
  String get copyScheduleTooltip;

  /// No description provided for @scheduleCopied.
  ///
  /// In en, this message translates to:
  /// **'Schedule details copied to clipboard!'**
  String get scheduleCopied;

  /// No description provided for @shareScheduleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share schedule'**
  String get shareScheduleTooltip;

  /// No description provided for @repeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatLabel;

  /// No description provided for @repeatEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get repeatEndDate;

  /// No description provided for @repeatNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get repeatNone;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repeatDaily;

  /// No description provided for @repeatWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get repeatWeekdays;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @updateScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Schedule'**
  String get updateScheduleTitle;

  /// No description provided for @updateRecurringContent.
  ///
  /// In en, this message translates to:
  /// **'This looks like a recurring schedule!\nHow would you like to update it?'**
  String get updateRecurringContent;

  /// No description provided for @updateThisOnly.
  ///
  /// In en, this message translates to:
  /// **'This only'**
  String get updateThisOnly;

  /// No description provided for @updateAllRecurring.
  ///
  /// In en, this message translates to:
  /// **'All recurring'**
  String get updateAllRecurring;

  /// No description provided for @googleRecurringSingleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Only this occurrence of the Google recurring event was updated!'**
  String get googleRecurringSingleUpdated;

  /// No description provided for @googleEventUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update Google Calendar event! Please try again!'**
  String get googleEventUpdateFailed;

  /// No description provided for @postponeToTomorrowTooltip.
  ///
  /// In en, this message translates to:
  /// **'Postpone to tomorrow'**
  String get postponeToTomorrowTooltip;

  /// No description provided for @postponedToTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Postponed to tomorrow ({date})!'**
  String postponedToTomorrow(String date);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @selectMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Open in Map'**
  String get selectMapTitle;

  /// No description provided for @openMapFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the map app!'**
  String get openMapFailed;

  /// No description provided for @deleteScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Schedule'**
  String get deleteScheduleTitle;

  /// No description provided for @deleteRecurringContent.
  ///
  /// In en, this message translates to:
  /// **'This looks like a recurring schedule!\nHow would you like to delete it?'**
  String get deleteRecurringContent;

  /// No description provided for @deleteThisOnly.
  ///
  /// In en, this message translates to:
  /// **'This only'**
  String get deleteThisOnly;

  /// No description provided for @deleteAllRecurring.
  ///
  /// In en, this message translates to:
  /// **'All recurring'**
  String get deleteAllRecurring;

  /// No description provided for @clearCompleted.
  ///
  /// In en, this message translates to:
  /// **'Clear done'**
  String get clearCompleted;

  /// No description provided for @clearCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Completed Schedules'**
  String get clearCompletedTitle;

  /// No description provided for @clearCompletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} completed schedule(s) on this date?'**
  String clearCompletedMessage(int count);

  /// No description provided for @includeGoogleEvents.
  ///
  /// In en, this message translates to:
  /// **'Also delete Google Calendar events ({count})'**
  String includeGoogleEvents(int count);

  /// No description provided for @completedCleared.
  ///
  /// In en, this message translates to:
  /// **'Completed schedules cleared!'**
  String get completedCleared;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @reminderNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get reminderNone;

  /// No description provided for @reminderOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get reminderOnTime;

  /// No description provided for @reminder10m.
  ///
  /// In en, this message translates to:
  /// **'10m before'**
  String get reminder10m;

  /// No description provided for @reminder30m.
  ///
  /// In en, this message translates to:
  /// **'30m before'**
  String get reminder30m;

  /// No description provided for @reminder1h.
  ///
  /// In en, this message translates to:
  /// **'1h before'**
  String get reminder1h;

  /// No description provided for @reminderStartingNow.
  ///
  /// In en, this message translates to:
  /// **'Starting now ({start} - {end})'**
  String reminderStartingNow(String start, String end);

  /// No description provided for @reminderCustomMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m before'**
  String reminderCustomMinutes(int minutes);

  /// No description provided for @reminderCustomHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h before'**
  String reminderCustomHours(int hours);

  /// No description provided for @reminderCustomDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d before'**
  String reminderCustomDays(int days);

  /// No description provided for @reminderStartsInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Starts in {minutes} min ({start} - {end})'**
  String reminderStartsInMinutes(int minutes, String start, String end);

  /// No description provided for @channelScheduleRemindersName.
  ///
  /// In en, this message translates to:
  /// **'Schedule Reminders'**
  String get channelScheduleRemindersName;

  /// No description provided for @channelScheduleRemindersDesc.
  ///
  /// In en, this message translates to:
  /// **'Notifications before scheduled events'**
  String get channelScheduleRemindersDesc;

  /// No description provided for @briefingDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Briefing'**
  String get briefingDialogTitle;

  /// No description provided for @briefingDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Get a daily summary of today\'s schedules at {time}!'**
  String briefingDialogContent(String time);

  /// No description provided for @briefingChangeTime.
  ///
  /// In en, this message translates to:
  /// **'Change Time'**
  String get briefingChangeTime;

  /// No description provided for @briefingTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn Off'**
  String get briefingTurnOff;

  /// No description provided for @briefingEnabledInfo.
  ///
  /// In en, this message translates to:
  /// **'Daily briefing set for {time}!'**
  String briefingEnabledInfo(String time);

  /// No description provided for @briefingDisabledInfo.
  ///
  /// In en, this message translates to:
  /// **'Daily briefing turned off!'**
  String get briefingDisabledInfo;

  /// No description provided for @briefingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Schedule Briefing'**
  String get briefingEmptyTitle;

  /// No description provided for @briefingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No schedules planned for today. Have a relaxing day!'**
  String get briefingEmptyBody;

  /// No description provided for @briefingCountTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} schedule(s) today'**
  String briefingCountTitle(int count);

  /// No description provided for @briefingFirstBody.
  ///
  /// In en, this message translates to:
  /// **'First: {time} {content}'**
  String briefingFirstBody(String time, String content);

  /// No description provided for @channelDailyBriefingName.
  ///
  /// In en, this message translates to:
  /// **'Daily Briefing'**
  String get channelDailyBriefingName;

  /// No description provided for @channelDailyBriefingDesc.
  ///
  /// In en, this message translates to:
  /// **'Daily morning schedule summary'**
  String get channelDailyBriefingDesc;

  /// No description provided for @notificationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Permission'**
  String get notificationPermissionTitle;

  /// No description provided for @notificationPermissionContent.
  ///
  /// In en, this message translates to:
  /// **'Notifications are currently disabled!\nWould you like to open Settings to enable notifications?'**
  String get notificationPermissionContent;

  /// No description provided for @defaultMapMenu.
  ///
  /// In en, this message translates to:
  /// **'Default Map ({mapName})'**
  String defaultMapMenu(String mapName);

  /// No description provided for @defaultMapDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Map App'**
  String get defaultMapDialogTitle;

  /// No description provided for @mapAskEveryTime.
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get mapAskEveryTime;

  /// No description provided for @mapNaver.
  ///
  /// In en, this message translates to:
  /// **'Naver Map'**
  String get mapNaver;

  /// No description provided for @mapKakao.
  ///
  /// In en, this message translates to:
  /// **'Kakao Map'**
  String get mapKakao;

  /// No description provided for @mapGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Maps'**
  String get mapGoogle;

  /// No description provided for @alwaysUseSelectedMap.
  ///
  /// In en, this message translates to:
  /// **'Always open with this map'**
  String get alwaysUseSelectedMap;

  /// No description provided for @defaultMapSaved.
  ///
  /// In en, this message translates to:
  /// **'Default map set to {mapName}!'**
  String defaultMapSaved(String mapName);

  /// No description provided for @backupSchedules.
  ///
  /// In en, this message translates to:
  /// **'Backup Schedules (Export JSON)'**
  String get backupSchedules;

  /// No description provided for @restoreSchedules.
  ///
  /// In en, this message translates to:
  /// **'Restore Schedules (Import JSON)'**
  String get restoreSchedules;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Exported {count} schedules to backup file!'**
  String backupSuccess(int count);

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restored {count} new schedules!'**
  String restoreSuccess(int count);

  /// No description provided for @restoreInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid schedule backup file!'**
  String get restoreInvalidFile;

  /// No description provided for @logoutConfirmPrefix.
  ///
  /// In en, this message translates to:
  /// **'Are you want to log out of\n'**
  String get logoutConfirmPrefix;

  /// No description provided for @logoutConfirmSuffix.
  ///
  /// In en, this message translates to:
  /// **'?'**
  String get logoutConfirmSuffix;

  /// No description provided for @logoutConfirmNoEmail.
  ///
  /// In en, this message translates to:
  /// **'Are you want to log out?'**
  String get logoutConfirmNoEmail;

  /// No description provided for @loggedOutInfo.
  ///
  /// In en, this message translates to:
  /// **'You have been logged out!'**
  String get loggedOutInfo;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'All your schedules will be permanently deleted!\nAre you want to delete your account?'**
  String get deleteAccountConfirm;

  /// No description provided for @accountDeletedInfo.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted!'**
  String get accountDeletedInfo;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete account!'**
  String get deleteAccountFailed;

  /// No description provided for @deleteAccountFailedWithCode.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete account! ({code})'**
  String deleteAccountFailedWithCode(String code);

  /// No description provided for @appInfoAndPrivacy.
  ///
  /// In en, this message translates to:
  /// **'App Info & Privacy'**
  String get appInfoAndPrivacy;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy & App Info'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'1. Data Collected\n• Email address and user ID for account authentication\n• Schedule data (title, date, time, location, memo) stored securely in Firebase Cloud Firestore\n\n2. Purpose of Use\n• Providing cross-device schedule synchronization, reminders, and optional Google Calendar integration\n\n3. Retention & Deletion\n• All personal data and schedules are permanently deleted immediately upon account deletion (\'Delete Account\' in the menu).'**
  String get privacyPolicyBody;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get openSourceLicenses;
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
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
