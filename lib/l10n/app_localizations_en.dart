// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Calendar Scheduler';

  @override
  String get save => 'Save';

  @override
  String get update => 'Update';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get settings => 'Settings';

  @override
  String get welcome => 'Welcome!';

  @override
  String get login => 'Log in';

  @override
  String get logout => 'Log out';

  @override
  String get signUp => 'Sign up';

  @override
  String get createAccountPrompt => 'Create a new account!';

  @override
  String get alreadyHaveAccountPrompt => 'Already have an account?';

  @override
  String get noAccountPrompt => 'Don\'t have an account?';

  @override
  String get signUpCompleteWelcome => 'Sign up complete! Welcome!';

  @override
  String get rememberEmail => 'Remember email';

  @override
  String get autoLogin => 'Auto login';

  @override
  String get orDivider => 'OR';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get emailHint => 'E-mail';

  @override
  String get passwordHint => 'Password';

  @override
  String get passwordLengthHint => 'Password (6~12 characters)';

  @override
  String get confirmPasswordHint => 'Confirm Password';

  @override
  String get enterPasswordHint => 'Enter your password!';

  @override
  String get confirmPasswordTitle => 'Confirm Password';

  @override
  String get enterEmailError => 'Please enter your e-mail!';

  @override
  String get invalidEmailFormatError => 'Please enter a valid e-mail format!';

  @override
  String get enterPasswordError => 'Please enter your password!';

  @override
  String get passwordLengthError => 'Please enter a password 6~12 characters!';

  @override
  String get confirmPasswordError => 'Please confirm your password!';

  @override
  String get passwordsDoNotMatchError => 'Passwords do not match!';

  @override
  String get incorrectPassword => 'Incorrect password!';

  @override
  String get authInvalidCredential => 'Invalid email or password!';

  @override
  String get authEmailInUse => 'This email is already registered!';

  @override
  String get authWeakPassword =>
      'Password is too weak! (at least 6 characters)';

  @override
  String get authInvalidEmail => 'Invalid email format!';

  @override
  String get googleSignInFailed => 'Google sign-in failed!';

  @override
  String get unknownError => 'An unknown error has occurred!';

  @override
  String authFailedWithCode(String code) {
    return 'Authentication failed! ($code)';
  }

  @override
  String signUpFailedWithCode(String code) {
    return 'Sign up failed! ($code)';
  }

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPasswordTitle => 'Reset Password';

  @override
  String get resetPasswordContent =>
      'Enter your registered email address!\nWe will send you a password reset link!';

  @override
  String get sendResetLink => 'Send Link';

  @override
  String get resetPasswordSent =>
      'Password reset email sent!\nCheck your inbox!';

  @override
  String get resetPasswordFailed =>
      'Failed to send reset email!\nPlease check your email address!';

  @override
  String get appLockMenuOn => 'App Lock: On';

  @override
  String get appLockMenuOff => 'App Lock: Off';

  @override
  String get appLockEnableReason => 'Authenticate to enable app lock!';

  @override
  String get appLockDisableReason => 'Authenticate to disable app lock!';

  @override
  String get appLockAuthReason => 'Authenticate to access your schedules!';

  @override
  String get appLockEnabledInfo => 'App lock has been enabled!';

  @override
  String get appLockDisabledInfo => 'App lock has been disabled!';

  @override
  String get appLockNotAvailableTitle => 'Device Lock Not Set';

  @override
  String get appLockNotAvailableContent =>
      'No biometrics or device passcode is set on this device!\nPlease set up a screen lock in device settings first!';

  @override
  String get appLockScreenTitle => 'App is Locked!';

  @override
  String get appLockUnlockButton => 'Unlock';

  @override
  String get accountTooltip => 'Account';

  @override
  String get languageLabel => 'Language: English';

  @override
  String get themeSystem => 'Theme: System';

  @override
  String get themeLight => 'Theme: Light';

  @override
  String get themeDark => 'Theme: Dark';

  @override
  String get completionBadgeOn => 'Completion Badge: On';

  @override
  String get completionBadgeOff => 'Completion Badge: Off';

  @override
  String get weekStartDay => 'Start week on';

  @override
  String get weekStartSunday => 'Start week on: Sun';

  @override
  String get weekStartMonday => 'Start week on: Mon';

  @override
  String get briefingMenuOff => 'Daily Briefing: OFF';

  @override
  String briefingMenuOn(String time) {
    return 'Daily Briefing: $time';
  }

  @override
  String defaultReminderMenu(String value) {
    return 'Default reminder: $value';
  }

  @override
  String get defaultReminderTitle => 'Default Reminder';

  @override
  String defaultReminderSaved(String value) {
    return 'Default reminder set to $value!';
  }

  @override
  String get widgetAllDay => 'All-day';

  @override
  String widgetMoreCount(int count) {
    return '+ $count more';
  }

  @override
  String widgetScheduleCount(int count) {
    return '$count schedules';
  }

  @override
  String get widgetNoTodaySchedules => 'No schedules today!';

  @override
  String get widgetNoWeeklyLeft => 'No schedules! (Sun-Wed)';

  @override
  String get widgetNoWeeklyRight => 'No schedules! (Thu-Sat)';

  @override
  String get selectYearMonthTitle => 'Select Year & Month';

  @override
  String get today => 'Today';

  @override
  String get monthView => 'Month';

  @override
  String get weekView => 'Week';

  @override
  String get timelineView => 'Timeline';

  @override
  String get listView => 'List';

  @override
  String get timelineAllDaySection => 'All-day';

  @override
  String get syncGoogleCalendarTooltip => 'Sync Google Calendar';

  @override
  String get ddayListTooltip => 'D-Day schedules';

  @override
  String get ddayListTitle => 'D-Day Schedules';

  @override
  String get noDdaySchedules =>
      'No D-Day schedules yet!\nTurn on \'D-Day Badge\' when adding a schedule!';

  @override
  String get ddayPastSection => 'Past';

  @override
  String get googleCalendarSynced => 'Google Calendar synced!';

  @override
  String get statusAll => 'All Status';

  @override
  String get statusIncomplete => 'Incomplete';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get searchSchedulesTooltip => 'Search schedules';

  @override
  String get searchHint => 'Search by content, location, notes, or tasks...';

  @override
  String searchResultsFound(int count) {
    return '$count found';
  }

  @override
  String get searchEnterKeyword =>
      'Enter a keyword or select a filter chip above!';

  @override
  String get searchNoMatching => 'No matching schedules found!';

  @override
  String scheduleCount(int count) {
    return 'Schedules: $count';
  }

  @override
  String get noSchedulesForDay => 'No schedules for this day!';

  @override
  String get noSchedulesForWeek => 'No schedules for this week!';

  @override
  String monthlyReportTitle(String month) {
    return '$month Report';
  }

  @override
  String get reportTotalSchedules => 'Total';

  @override
  String get reportCompletedSchedules => 'Completed';

  @override
  String get reportRemainingSchedules => 'Remaining';

  @override
  String get reportCategoryBreakdown => 'By Category';

  @override
  String get reportNoData => 'No schedules in this month yet!';

  @override
  String get saveTemplate => 'Save template';

  @override
  String get templateSaved => 'Saved as template!';

  @override
  String get templateApplied => 'Template applied!';

  @override
  String get deleteTemplateTitle => 'Delete Template';

  @override
  String deleteTemplateConfirm(String title) {
    return 'Delete template \'$title\'?';
  }

  @override
  String get templateDeleted => 'Template deleted!';

  @override
  String get filterAll => 'All';

  @override
  String get tagPurple => 'Purple';

  @override
  String get tagBlue => 'Blue';

  @override
  String get tagMint => 'Mint';

  @override
  String get tagCoral => 'Coral';

  @override
  String get tagAmber => 'Amber';

  @override
  String daySchedulesCopied(int count) {
    return 'Copied $count schedules!';
  }

  @override
  String get quickAddTitle => 'Quick Add Schedule';

  @override
  String get quickAddHint => 'e.g., Tomorrow 3pm Dentist, Fri 19:30 Dinner';

  @override
  String get quickAddButton => 'Add';

  @override
  String get quickAddSuccess => 'Schedule added!';

  @override
  String get startDateLabel => 'Start Date';

  @override
  String get endDateLabel => 'End Date';

  @override
  String get startTimeLabel => 'Start time';

  @override
  String get endTimeLabel => 'End time';

  @override
  String scheduleConflictSingle(String title, String timeRange) {
    return 'Overlaps with \"$title\" ($timeRange)!';
  }

  @override
  String scheduleConflictMultiple(String title, int count) {
    return 'Overlaps with \"$title\" and $count more!';
  }

  @override
  String get oclockSuffix => 'o\'clock';

  @override
  String get hourUnit => 'h';

  @override
  String get minuteUnit => 'm';

  @override
  String get allDayLabel => 'All-day';

  @override
  String get allDayToggle => 'All-day event';

  @override
  String multiDayNextDayTime(int days) {
    return '+${days}d';
  }

  @override
  String get multiDayPrevDayTime => 'Prev day';

  @override
  String get multiDayOngoingLabel => 'Ongoing';

  @override
  String get contentLabel => 'Content';

  @override
  String get enterContentError => 'Please enter the content!';

  @override
  String get endTimeAfterStartError => 'End time must be after start time!';

  @override
  String get addLocationHint => 'Add location (Optional)';

  @override
  String get addMemoHint => 'Add memo (Optional)';

  @override
  String get checklistLabel => 'Checklist';

  @override
  String get checklistHint => 'Add a sub-task (Optional)';

  @override
  String get checklistAddButton => 'Add';

  @override
  String get ddayLabel => 'D-Day Badge';

  @override
  String get ddaySubtitle => 'Show countdown badge on schedule card';

  @override
  String get savingSchedules => 'Saving schedules...';

  @override
  String get duplicateSchedule => 'Duplicate';

  @override
  String get duplicateScheduleTooltip => 'Duplicate to another date';

  @override
  String get copyDaySchedulesTooltip => 'Copy all schedules to another date';

  @override
  String get scheduleDuplicated => 'Schedule duplicated!';

  @override
  String get copyScheduleTooltip => 'Copy schedule info';

  @override
  String get scheduleCopied => 'Schedule details copied to clipboard!';

  @override
  String get shareScheduleTooltip => 'Share schedule';

  @override
  String get repeatLabel => 'Repeat';

  @override
  String get repeatEndDate => 'End date';

  @override
  String get repeatNone => 'None';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatWeekdays => 'Weekdays';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatYearly => 'Yearly';

  @override
  String get updateScheduleTitle => 'Update Schedule';

  @override
  String get updateRecurringContent =>
      'This looks like a recurring schedule!\nHow would you like to update it?';

  @override
  String get updateThisOnly => 'This only';

  @override
  String get updateAllRecurring => 'All recurring';

  @override
  String get googleRecurringSingleUpdated =>
      'Only this occurrence of the Google recurring event was updated!';

  @override
  String get googleEventUpdateFailed =>
      'Failed to update Google Calendar event! Please try again!';

  @override
  String get postponeToTomorrowTooltip => 'Postpone to tomorrow';

  @override
  String postponedToTomorrow(String date) {
    return 'Postponed to tomorrow ($date)!';
  }

  @override
  String get undo => 'Undo';

  @override
  String get selectMapTitle => 'Open in Map';

  @override
  String get openMapFailed => 'Could not open the map app!';

  @override
  String get deleteScheduleTitle => 'Delete Schedule';

  @override
  String get deleteRecurringContent =>
      'This looks like a recurring schedule!\nHow would you like to delete it?';

  @override
  String get deleteThisOnly => 'This only';

  @override
  String get deleteAllRecurring => 'All recurring';

  @override
  String get clearCompleted => 'Clear done';

  @override
  String get clearCompletedTitle => 'Clear Completed Schedules';

  @override
  String clearCompletedMessage(int count) {
    return 'Delete $count completed schedule(s) on this date?';
  }

  @override
  String includeGoogleEvents(int count) {
    return 'Also delete Google Calendar events ($count)';
  }

  @override
  String get completedCleared => 'Completed schedules cleared!';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String get reminderNone => 'None';

  @override
  String get reminderOnTime => 'On time';

  @override
  String get reminder10m => '10m before';

  @override
  String get reminder30m => '30m before';

  @override
  String get reminder1h => '1h before';

  @override
  String reminderStartingNow(String start, String end) {
    return 'Starting now ($start - $end)';
  }

  @override
  String reminderCustomMinutes(int minutes) {
    return '${minutes}m before';
  }

  @override
  String reminderCustomHours(int hours) {
    return '${hours}h before';
  }

  @override
  String reminderCustomDays(int days) {
    return '${days}d before';
  }

  @override
  String reminderStartsInMinutes(int minutes, String start, String end) {
    return 'Starts in $minutes min ($start - $end)';
  }

  @override
  String get channelScheduleRemindersName => 'Schedule Reminders';

  @override
  String get channelScheduleRemindersDesc =>
      'Notifications before scheduled events';

  @override
  String get briefingDialogTitle => 'Daily Briefing';

  @override
  String briefingDialogContent(String time) {
    return 'Get a daily summary of today\'s schedules at $time!';
  }

  @override
  String get briefingChangeTime => 'Change Time';

  @override
  String get briefingTurnOff => 'Turn Off';

  @override
  String briefingEnabledInfo(String time) {
    return 'Daily briefing set for $time!';
  }

  @override
  String get briefingDisabledInfo => 'Daily briefing turned off!';

  @override
  String get briefingEmptyTitle => 'Today\'s Schedule Briefing';

  @override
  String get briefingEmptyBody =>
      'No schedules planned for today. Have a relaxing day!';

  @override
  String briefingCountTitle(int count) {
    return '$count schedule(s) today';
  }

  @override
  String briefingFirstBody(String time, String content) {
    return 'First: $time $content';
  }

  @override
  String get channelDailyBriefingName => 'Daily Briefing';

  @override
  String get channelDailyBriefingDesc => 'Daily morning schedule summary';

  @override
  String get notificationPermissionTitle => 'Notification Permission';

  @override
  String get notificationPermissionContent =>
      'Notifications are currently disabled!\nWould you like to open Settings to enable notifications?';

  @override
  String defaultMapMenu(String mapName) {
    return 'Default Map ($mapName)';
  }

  @override
  String get defaultMapDialogTitle => 'Default Map App';

  @override
  String get mapAskEveryTime => 'Ask every time';

  @override
  String get mapNaver => 'Naver Map';

  @override
  String get mapKakao => 'Kakao Map';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get alwaysUseSelectedMap => 'Always open with this map';

  @override
  String defaultMapSaved(String mapName) {
    return 'Default map set to $mapName!';
  }

  @override
  String get backupSchedules => 'Backup Schedules (Export JSON)';

  @override
  String get restoreSchedules => 'Restore Schedules (Import JSON)';

  @override
  String backupSuccess(int count) {
    return 'Exported $count schedules to backup file!';
  }

  @override
  String restoreSuccess(int count) {
    return 'Restored $count new schedules!';
  }

  @override
  String get restoreInvalidFile => 'Invalid schedule backup file!';

  @override
  String get logoutConfirmPrefix => 'Are you want to log out of\n';

  @override
  String get logoutConfirmSuffix => '?';

  @override
  String get logoutConfirmNoEmail => 'Are you want to log out?';

  @override
  String get loggedOutInfo => 'You have been logged out!';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountConfirm =>
      'All your schedules will be permanently deleted!\nAre you want to delete your account?';

  @override
  String get accountDeletedInfo => 'Your account has been deleted!';

  @override
  String get deleteAccountFailed => 'Failed to delete account!';

  @override
  String deleteAccountFailedWithCode(String code) {
    return 'Failed to delete account! ($code)';
  }

  @override
  String get appInfoAndPrivacy => 'App Info & Privacy';

  @override
  String get privacyPolicyTitle => 'Privacy Policy & App Info';

  @override
  String get privacyPolicyBody =>
      '1. Data Collected\n• Email address and user ID for account authentication\n• Schedule data (title, date, time, location, memo) stored securely in Firebase Cloud Firestore\n\n2. Purpose of Use\n• Providing cross-device schedule synchronization, reminders, and optional Google Calendar integration\n\n3. Retention & Deletion\n• All personal data and schedules are permanently deleted immediately upon account deletion (\'Delete Account\' in the menu).';

  @override
  String get openSourceLicenses => 'Open Source Licenses';
}
