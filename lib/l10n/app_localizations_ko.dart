// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '캘린더 스케줄러';

  @override
  String get welcome => '환영합니다!';

  @override
  String get login => '로그인';

  @override
  String get logout => '로그아웃';

  @override
  String get save => '저장';

  @override
  String get update => '수정';

  @override
  String get done => '완료';

  @override
  String get cancel => '취소';

  @override
  String get delete => '삭제';

  @override
  String scheduleCount(int count) {
    return '일정 개수 : $count개';
  }

  @override
  String get logoutConfirmPrefix => '정말 다음 계정에서 로그아웃하시겠습니까?\n';

  @override
  String get logoutConfirmSuffix => '';

  @override
  String get logoutConfirmNoEmail => '정말 로그아웃하시겠습니까?';

  @override
  String get loggedOutInfo => '로그아웃되었습니다!';

  @override
  String get deleteAccount => '회원 탈퇴';

  @override
  String get deleteAccountConfirm => '모든 일정이 영구적으로 삭제됩니다!\n정말 계정을 삭제하시겠습니까?';

  @override
  String get accountDeletedInfo => '계정이 삭제되었습니다!';

  @override
  String get incorrectPassword => '비밀번호가 일치하지 않습니다!';

  @override
  String deleteAccountFailedWithCode(String code) {
    return '계정 삭제에 실패했습니다! ($code)';
  }

  @override
  String get deleteAccountFailed => '계정 삭제에 실패했습니다!';
}
