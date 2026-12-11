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
  String get welcome => 'Welcome!';

  @override
  String get login => 'Log in';

  @override
  String get logout => 'Log out';

  @override
  String get save => 'Save';

  @override
  String get update => 'Update';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String scheduleCount(int count) {
    return 'Number of schedules : $count';
  }

  @override
  String get logoutConfirmPrefix => 'Are you sure you want to log out of\n';

  @override
  String get logoutConfirmSuffix => '?';

  @override
  String get logoutConfirmNoEmail => 'Are you sure you want to log out?';

  @override
  String get loggedOutInfo => 'You have been logged out!';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountConfirm =>
      'All your schedules will be permanently deleted!\nAre you sure you want to delete your account?';

  @override
  String get accountDeletedInfo => 'Your account has been deleted!';

  @override
  String get incorrectPassword => 'Incorrect password!';

  @override
  String deleteAccountFailedWithCode(String code) {
    return 'Failed to delete account! ($code)';
  }

  @override
  String get deleteAccountFailed => 'Failed to delete account!';
}
