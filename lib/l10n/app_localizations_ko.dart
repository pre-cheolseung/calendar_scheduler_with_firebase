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
  String get save => '저장';

  @override
  String get update => '수정';

  @override
  String get done => '완료';

  @override
  String get cancel => '취소';

  @override
  String get confirm => '확인';

  @override
  String get delete => '삭제';

  @override
  String get close => '닫기';

  @override
  String get settings => '설정으로 이동';

  @override
  String get welcome => '환영합니다!';

  @override
  String get login => '로그인';

  @override
  String get logout => '로그아웃';

  @override
  String get signUp => '회원가입';

  @override
  String get createAccountPrompt => '새 계정을 만들어 보세요!';

  @override
  String get alreadyHaveAccountPrompt => '이미 계정이 있으신가요?';

  @override
  String get noAccountPrompt => '계정이 없으신가요?';

  @override
  String get signUpCompleteWelcome => '회원가입이 완료되었습니다! 환영합니다!';

  @override
  String get rememberEmail => '이메일 저장';

  @override
  String get autoLogin => '자동 로그인';

  @override
  String get orDivider => '또는';

  @override
  String get continueWithGoogle => 'Google로 계속하기';

  @override
  String get emailHint => '이메일';

  @override
  String get passwordHint => '비밀번호';

  @override
  String get passwordLengthHint => '비밀번호 (6~12자)';

  @override
  String get confirmPasswordHint => '비밀번호 확인';

  @override
  String get enterPasswordHint => '비밀번호를 입력해 주세요!';

  @override
  String get confirmPasswordTitle => '비밀번호 확인';

  @override
  String get enterEmailError => '이메일을 입력해 주세요!';

  @override
  String get invalidEmailFormatError => '올바른 이메일 형식을 입력해 주세요!';

  @override
  String get enterPasswordError => '비밀번호를 입력해 주세요!';

  @override
  String get passwordLengthError => '비밀번호를 6~12자로 입력해 주세요!';

  @override
  String get confirmPasswordError => '비밀번호 확인을 입력해 주세요!';

  @override
  String get passwordsDoNotMatchError => '비밀번호가 일치하지 않습니다!';

  @override
  String get incorrectPassword => '비밀번호가 일치하지 않습니다!';

  @override
  String get authInvalidCredential => '이메일 또는 비밀번호가 올바르지 않습니다!';

  @override
  String get authEmailInUse => '이미 가입된 이메일입니다!';

  @override
  String get authWeakPassword => '비밀번호가 너무 약합니다! (최소 6자 이상)';

  @override
  String get authInvalidEmail => '유효하지 않은 이메일 형식입니다!';

  @override
  String get googleSignInFailed => 'Google 로그인에 실패했습니다!';

  @override
  String get unknownError => '알 수 없는 오류가 발생했습니다!';

  @override
  String authFailedWithCode(String code) {
    return '인증에 실패했습니다! ($code)';
  }

  @override
  String signUpFailedWithCode(String code) {
    return '회원가입에 실패했습니다! ($code)';
  }

  @override
  String get forgotPassword => '비밀번호를 잊으셨나요?';

  @override
  String get resetPasswordTitle => '비밀번호 재설정';

  @override
  String get resetPasswordContent =>
      '가입하신 이메일 주소를 입력해 주세요!\n비밀번호 재설정 링크를 보내드립니다!';

  @override
  String get sendResetLink => '링크 전송';

  @override
  String get resetPasswordSent => '비밀번호 재설정 메일을 발송했습니다!\n메일함을 확인해 주세요!';

  @override
  String get resetPasswordFailed => '재설정 메일 발송에 실패했습니다!\n이메일 주소를 확인해 주세요!';

  @override
  String get appLockMenuOn => '앱 잠금: 켜짐';

  @override
  String get appLockMenuOff => '앱 잠금: 꺼짐';

  @override
  String get appLockEnableReason => '앱 잠금을 설정하려면 본인 인증을 진행해 주세요!';

  @override
  String get appLockDisableReason => '앱 잠금을 해제하려면 본인 인증을 진행해 주세요!';

  @override
  String get appLockAuthReason => '일정을 확인하려면 본인 인증을 진행해 주세요!';

  @override
  String get appLockEnabledInfo => '앱 잠금이 활성화되었습니다!';

  @override
  String get appLockDisabledInfo => '앱 잠금이 해제되었습니다!';

  @override
  String get appLockNotAvailableTitle => '기기 잠금 미설정';

  @override
  String get appLockNotAvailableContent =>
      '이 기기에 지문, Face ID 또는 화면 잠금(PIN/패턴)이 설정되어 있지 않습니다!\n기기 설정에서 먼저 잠금 방식을 등록해 주세요!';

  @override
  String get appLockScreenTitle => '앱이 잠겨 있습니다!';

  @override
  String get appLockUnlockButton => '잠금 해제';

  @override
  String get accountTooltip => '계정';

  @override
  String get languageLabel => '언어: 한국어';

  @override
  String get themeSystem => '테마: 시스템';

  @override
  String get themeLight => '테마: 라이트';

  @override
  String get themeDark => '테마: 다크';

  @override
  String get completionBadgeOn => '달성률 배지: 켜짐';

  @override
  String get completionBadgeOff => '달성률 배지: 꺼짐';

  @override
  String get weekStartDay => '주 시작 요일';

  @override
  String get weekStartSunday => '주 시작 요일: 일';

  @override
  String get weekStartMonday => '주 시작 요일: 월';

  @override
  String get briefingMenuOff => '일정 브리핑: 끔';

  @override
  String briefingMenuOn(String time) {
    return '일정 브리핑: $time';
  }

  @override
  String defaultReminderMenu(String value) {
    return '기본 알림: $value';
  }

  @override
  String get defaultReminderTitle => '기본 알림 시간 설정';

  @override
  String defaultReminderSaved(String value) {
    return '새 일정 기본 알림이 \'$value\'(으)로 설정되었습니다!';
  }

  @override
  String get widgetAllDay => '종일';

  @override
  String widgetMoreCount(int count) {
    return '+ $count개 더보기';
  }

  @override
  String widgetScheduleCount(int count) {
    return '일정 $count개';
  }

  @override
  String get widgetNoTodaySchedules => '오늘 등록된 일정이 없습니다!';

  @override
  String get widgetNoWeeklyLeft => '일정이 없습니다! (일-수)';

  @override
  String get widgetNoWeeklyRight => '일정이 없습니다! (목-토)';

  @override
  String get selectYearMonthTitle => '연도 및 월 선택';

  @override
  String get today => '오늘';

  @override
  String get monthView => '월간';

  @override
  String get weekView => '주간';

  @override
  String get timelineView => '타임라인';

  @override
  String get listView => '리스트';

  @override
  String get timelineAllDaySection => '종일 일정';

  @override
  String get syncGoogleCalendarTooltip => 'Google 캘린더 동기화';

  @override
  String get ddayListTooltip => 'D-Day 모아보기';

  @override
  String get ddayListTitle => 'D-Day 일정 모아보기';

  @override
  String get noDdaySchedules =>
      '등록된 D-Day 일정이 없습니다!\n일정 등록 시 \'D-Day 배지 표시\'를 켜보세요!';

  @override
  String get ddayPastSection => '지난 D-Day';

  @override
  String get googleCalendarSynced => 'Google 캘린더와 동기화되었습니다!';

  @override
  String get statusAll => '전체 상태';

  @override
  String get statusIncomplete => '미완료';

  @override
  String get statusCompleted => '완료';

  @override
  String get searchSchedulesTooltip => '일정 검색';

  @override
  String get searchHint => '내용, 장소, 메모 또는 할 일 검색...';

  @override
  String searchResultsFound(int count) {
    return '검색 결과 $count건';
  }

  @override
  String get searchEnterKeyword => '검색어를 입력하거나 위 필터 칩을 선택해 보세요!';

  @override
  String get searchNoMatching => '일치하는 일정이 없습니다!';

  @override
  String scheduleCount(int count) {
    return '일정 개수: $count개';
  }

  @override
  String get noSchedulesForDay => '이 날짜에 등록된 일정이 없습니다!';

  @override
  String get noSchedulesForWeek => '이번 주에 등록된 일정이 없습니다!';

  @override
  String monthlyReportTitle(String month) {
    return '$month 일정 리포트';
  }

  @override
  String get reportTotalSchedules => '전체 일정';

  @override
  String get reportCompletedSchedules => '완료됨';

  @override
  String get reportRemainingSchedules => '남은 일정';

  @override
  String get reportCategoryBreakdown => '카테고리별 분포';

  @override
  String get reportNoData => '이 달에 등록된 일정이 없습니다!';

  @override
  String get saveTemplate => '템플릿 저장';

  @override
  String get templateSaved => '자주 쓰는 템플릿으로 저장했습니다!';

  @override
  String get templateApplied => '템플릿이 적용되었습니다!';

  @override
  String get deleteTemplateTitle => '템플릿 삭제';

  @override
  String deleteTemplateConfirm(String title) {
    return '\'$title\' 템플릿을 삭제할까요?';
  }

  @override
  String get templateDeleted => '템플릿을 삭제했습니다!';

  @override
  String get filterAll => '전체';

  @override
  String get tagPurple => '보라';

  @override
  String get tagBlue => '파랑';

  @override
  String get tagMint => '민트';

  @override
  String get tagCoral => '코랄';

  @override
  String get tagAmber => '앰버';

  @override
  String daySchedulesCopied(int count) {
    return '$count개의 일정을 복제했습니다!';
  }

  @override
  String get quickAddTitle => '빠른 일정 입력';

  @override
  String get quickAddHint => '예: 내일 오후 3시 치과, 금요일 19시 30분 저녁 약속';

  @override
  String get quickAddButton => '바로 추가';

  @override
  String get quickAddSuccess => '일정이 빠르게 등록되었습니다!';

  @override
  String get startDateLabel => '시작일';

  @override
  String get endDateLabel => '종료일';

  @override
  String get startTimeLabel => '시작 시간';

  @override
  String get endTimeLabel => '종료 시간';

  @override
  String scheduleConflictSingle(String title, String timeRange) {
    return '$timeRange \"$title\" 일정과 시간이 겹칩니다!';
  }

  @override
  String scheduleConflictMultiple(String title, int count) {
    return '\"$title\" 외 $count건의 일정과 시간이 겹칩니다!';
  }

  @override
  String get oclockSuffix => '시';

  @override
  String get hourUnit => '시';

  @override
  String get minuteUnit => '분';

  @override
  String get allDayLabel => '종일';

  @override
  String get allDayToggle => '종일 일정';

  @override
  String multiDayNextDayTime(int days) {
    return '+$days일';
  }

  @override
  String get multiDayPrevDayTime => '전일';

  @override
  String get multiDayOngoingLabel => '진행중';

  @override
  String get contentLabel => '일정 내용';

  @override
  String get enterContentError => '일정 내용을 입력해 주세요!';

  @override
  String get endTimeAfterStartError => '종료 시간은 시작 시간보다 뒤여야 합니다!';

  @override
  String get addLocationHint => '장소 추가 (선택)';

  @override
  String get addMemoHint => '메모 추가 (선택)';

  @override
  String get checklistLabel => '체크리스트';

  @override
  String get checklistHint => '할 일 항목 추가 (선택)';

  @override
  String get checklistAddButton => '추가';

  @override
  String get ddayLabel => 'D-Day 배지';

  @override
  String get ddaySubtitle => '일정 카드에 남은 일수(D-3, D-Day) 표시';

  @override
  String get savingSchedules => '일정을 저장하는 중...';

  @override
  String get duplicateSchedule => '일정 복제';

  @override
  String get duplicateScheduleTooltip => '다른 날짜로 일정 복제';

  @override
  String get copyDaySchedulesTooltip => '이 날의 일정 전체를 다른 날짜로 복사';

  @override
  String get scheduleDuplicated => '일정이 복제되었습니다!';

  @override
  String get copyScheduleTooltip => '일정 정보 복사';

  @override
  String get scheduleCopied => '일정 정보가 클립보드에 복사되었습니다!';

  @override
  String get shareScheduleTooltip => '일정 공유하기';

  @override
  String get repeatLabel => '반복';

  @override
  String get repeatEndDate => '종료일';

  @override
  String get repeatNone => '반복 안 함';

  @override
  String get repeatDaily => '매일';

  @override
  String get repeatWeekdays => '평일 (월~금)';

  @override
  String get repeatWeekly => '매주';

  @override
  String get repeatMonthly => '매월';

  @override
  String get repeatYearly => '매년';

  @override
  String get updateScheduleTitle => '일정 수정';

  @override
  String get updateRecurringContent => '반복 일정으로 보입니다!\n어떻게 수정하시겠습니까?';

  @override
  String get updateThisOnly => '이 일정만';

  @override
  String get updateAllRecurring => '모든 반복 일정';

  @override
  String get googleRecurringSingleUpdated => 'Google 반복 일정 중 해당 날짜만 수정되었습니다!';

  @override
  String get googleEventUpdateFailed => 'Google 캘린더 일정 수정에 실패했습니다! 다시 시도해 주세요!';

  @override
  String get postponeToTomorrowTooltip => '내일로 미루기';

  @override
  String postponedToTomorrow(String date) {
    return '내일($date)로 미뤘습니다!';
  }

  @override
  String get undo => '실행 취소';

  @override
  String get selectMapTitle => '지도 앱 선택';

  @override
  String get openMapFailed => '지도 앱을 열 수 없습니다!';

  @override
  String get deleteScheduleTitle => '일정 삭제';

  @override
  String get deleteRecurringContent => '반복 일정으로 보입니다!\n어떻게 삭제하시겠습니까?';

  @override
  String get deleteThisOnly => '이 일정만';

  @override
  String get deleteAllRecurring => '모든 반복 일정';

  @override
  String get clearCompleted => '완료 정리';

  @override
  String get clearCompletedTitle => '완료된 일정 정리';

  @override
  String clearCompletedMessage(int count) {
    return '이 날짜의 완료된 일정 $count개를 삭제할까요?';
  }

  @override
  String includeGoogleEvents(int count) {
    return '구글 캘린더 일정($count개)도 함께 삭제';
  }

  @override
  String get completedCleared => '완료된 일정을 정리했습니다!';

  @override
  String get reminderLabel => '알림';

  @override
  String get reminderNone => '없음';

  @override
  String get reminderOnTime => '정시';

  @override
  String get reminder10m => '10분 전';

  @override
  String get reminder30m => '30분 전';

  @override
  String get reminder1h => '1시간 전';

  @override
  String reminderStartingNow(String start, String end) {
    return '지금 시작 ($start - $end)';
  }

  @override
  String reminderCustomMinutes(int minutes) {
    return '$minutes분 전';
  }

  @override
  String reminderCustomHours(int hours) {
    return '$hours시간 전';
  }

  @override
  String reminderCustomDays(int days) {
    return '$days일 전';
  }

  @override
  String reminderStartsInMinutes(int minutes, String start, String end) {
    return '$minutes분 후 시작 ($start - $end)';
  }

  @override
  String get channelScheduleRemindersName => '일정 알림';

  @override
  String get channelScheduleRemindersDesc => '예정된 일정 시작 전 알림';

  @override
  String get briefingDialogTitle => '오늘 일정 브리핑';

  @override
  String briefingDialogContent(String time) {
    return '매일 $time에 오늘 등록된 일정 요약을 알림으로 받아봅니다!';
  }

  @override
  String get briefingChangeTime => '시간 변경';

  @override
  String get briefingTurnOff => '알림 끄기';

  @override
  String briefingEnabledInfo(String time) {
    return '매일 $time에 일정 브리핑 알림이 설정되었습니다!';
  }

  @override
  String get briefingDisabledInfo => '일정 브리핑 알림이 꺼졌습니다!';

  @override
  String get briefingEmptyTitle => '오늘의 일정 브리핑';

  @override
  String get briefingEmptyBody => '오늘 예정된 일정이 없습니다. 여유로운 하루 보내세요!';

  @override
  String briefingCountTitle(int count) {
    return '오늘 일정 $count개';
  }

  @override
  String briefingFirstBody(String time, String content) {
    return '첫 일정: $time $content';
  }

  @override
  String get channelDailyBriefingName => '오늘 일정 브리핑';

  @override
  String get channelDailyBriefingDesc => '매일 아침 오늘의 일정 요약 알림';

  @override
  String get notificationPermissionTitle => '알림 권한 안내';

  @override
  String get notificationPermissionContent =>
      '현재 알림 권한이 꺼져 있습니다!\n알림을 받으려면 설정에서 권한을 허용해 주세요!';

  @override
  String defaultMapMenu(String mapName) {
    return '기본 지도 ($mapName)';
  }

  @override
  String get defaultMapDialogTitle => '기본 지도 앱';

  @override
  String get mapAskEveryTime => '매번 선택';

  @override
  String get mapNaver => '네이버 지도';

  @override
  String get mapKakao => '카카오 맵';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get alwaysUseSelectedMap => '다음부터 이 지도로 계속 열기';

  @override
  String defaultMapSaved(String mapName) {
    return '기본 지도가 $mapName(으)로 설정되었습니다!';
  }

  @override
  String get backupSchedules => '일정 백업 (JSON 내보내기)';

  @override
  String get restoreSchedules => '일정 복원 (JSON 불러오기)';

  @override
  String backupSuccess(int count) {
    return '$count개의 일정을 백업 파일로 내보냈습니다!';
  }

  @override
  String restoreSuccess(int count) {
    return '$count개의 새 일정을 복원했습니다!';
  }

  @override
  String get restoreInvalidFile => '올바른 일정 백업 파일이 아닙니다!';

  @override
  String get logoutConfirmPrefix => '다음 계정에서 로그아웃하시겠습니까?\n';

  @override
  String get logoutConfirmSuffix => '';

  @override
  String get logoutConfirmNoEmail => '로그아웃하시겠습니까?';

  @override
  String get loggedOutInfo => '로그아웃되었습니다!';

  @override
  String get deleteAccount => '회원 탈퇴';

  @override
  String get deleteAccountConfirm => '모든 일정이 영구적으로 삭제됩니다!\n계정을 삭제하시겠습니까?';

  @override
  String get accountDeletedInfo => '계정이 삭제되었습니다!';

  @override
  String get deleteAccountFailed => '계정 삭제에 실패했습니다!';

  @override
  String deleteAccountFailedWithCode(String code) {
    return '계정 삭제에 실패했습니다! ($code)';
  }

  @override
  String get appInfoAndPrivacy => '앱 정보 / 개인정보처리방침';

  @override
  String get privacyPolicyTitle => '개인정보처리방침 및 앱 정보';

  @override
  String get privacyPolicyBody =>
      '1. 수집하는 개인정보 항목\n• 계정 인증을 위한 이메일 주소 및 사용자 식별자(UID)\n• 일정 데이터(제목, 날짜, 시간, 장소, 메모) — Firebase Cloud Firestore에 안전하게 암호화 저장\n\n2. 개인정보의 이용 목적\n• 기기 간 일정 동기화, 로컬 푸시 알림, Google 캘린더 선택 연동 제공\n\n3. 보유 기간 및 즉시 파기\n• 우측 상단 계정 메뉴의 \'회원탈퇴\' 실행 시 모든 개인정보와 일정 데이터는 즉시 영구 삭제됩니다.';

  @override
  String get openSourceLicenses => '오픈소스 라이선스';
}
