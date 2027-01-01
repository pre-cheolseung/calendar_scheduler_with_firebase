# Calendar Scheduler

An app for saving and viewing schedules by date and time.

- Flutter 3.47.7
- Dart 3.13.5

## Preparation

- Table Calendar plugin
- Global state management
- Cache and positive response

## Key Components

- TableCalendar
- PadLeft
- IntrinsicHeight
- FloatingActionButton
- ModalBottomSheet
- TextFormField
- MediaQuery
- Code Generation
- StreamBuilder
- ListView
- REST API
- Provider
- Cache
- Firebase

## Additional Components

- DateFormat
- GoogleCalendar

## Plugin

- app_settings: ^9.1.0
- local_auth: ^3.0.4
- local_auth_android: ^2.4.0
- cloud_firestore: ^7.2.0
- cupertino_icons: ^1.0.8
- file_picker: ^13.6.3
- firebase_auth: ^7.1.0
- firebase_core: ^5.2.0
- flutter_local_notifications: ^23.0.4
- flutter_secure_storage: ^11.2.0
- google_sign_in: ^7.2.0
- home_widget: ^0.10.0
- http: ^1.6.0
- intl: ^0.20.3
- path_provider: ^2.1.7
- provider: ^6.1.5+1
- shared_preferences: ^2.5.6
- share_plus: ^13.3.1
- table_calendar: ^3.3.0
- uuid: ^4.6.0
- timezone: ^0.11.2
- url_launcher: ^6.3.3
- flutter_lints: ^6.0.0

## Features

- Screen rotation lock (portrait only)
- Home screen widget support
  - Transparency adjustable (not supported on iOS)
- English and Korean support
- Support for light and dark modes
- Sign up and log in
  - JWT
  - Firebase
    - Google Social Login
  - Email-only keyboard applied
  - Email saving available
  - Automatically log in if you do not log out
- Biometric authentication and device lock screen enable app locking
- Press and hold the Add Date button to enter a natural language date (Quick Add)
- Click the Add Schedule button to open a new schedule form
  - Press and hold a calendar date to quickly add an event
- Create a new event by entering event information in the new form
  - Quick input for frequently used schedule templates (tab: apply immediately / press and hold: delete)
  - Time selection popup
  - Schedule repetition (daily, weekday, weekly, monthly)
    - Set default notification time automatically
  - Location and notes can be included
    - View the location tab directly in the map app
  - To-Do items can be listed
  - Schedule tag color can be specified
  - Push notifications available before the schedule starts
- Store the schedule in an SQLite database or on a server
  - Drift
  - Provider
- Tap a date to view the events for that specific date
  - Quick year/month jumps available via the year/month title tab at the top of the calendar
  - Weekday start date can be switched (Sunday / Monday)
  - Sort by start time (if same, sort by end time)
  - Mark dates with a dot
    - Multicolor markers for calendar date cells (up to 4 category color dots per schedule)
  - Week-level views available (clicking a date scrolls to the top for that date)
  - Timeline view available
  - Swipe up to switch to a week-by-week calendar, swipe down to switch to a month-by-month calendar
  - Check how many events are scheduled for the given date
  - Filter by category (color tags and Google Calendar)
  - Important schedule D-Day countdown badge
    - Click to view the monthly schedule statistics report sheet
  - Schedule details can be shared via KakaoTalk or message
- View all registered D-Day schedules
- Keyword search available
- Google Calendar integration (read-only)
  - Real-time inquiry
  - Automatic refresh every 3 minutes
  - App return auto-refresh
  - Swipe down on the schedule list to refresh
  - Manual button synchronization
- The previous schedule is moved to the bottom
- It is possible to postpone the unfinished schedule to tomorrow
- Schedule completion can be marked with checkboxes (schedules are divided with a translucent card and horizontal lines)
  - Summary mini badge for this month's schedule completion rate
- Schedule can be modified
- Schedule information can be copied to the clipboard
- Schedule can be duplicated to another date (Long-press the button or schedule card in the bottom sheet)
- Entire day's schedule can be duplicated to another date
- Swipe the schedule from right to left to delete
  - Single schedule
  - Batch repeat schedule
  - Organize completed schedules all at once
- Apply caching and positive responses to make it appear as if there is no latency
- Schedule backup and restore available
- Privacy policy and open source license page
- Delete account, including identity verification
- Common componentization of AppDialog, AppSnackBar, LoadingOverlay, AppLifecycleObserver

## 기능

- 화면 회전 잠금 (세로 화면 전용)
- 홈 화면 위젯 지원
  - 투명도 조절 가능 (iOS 미지원)
- 한국어 및 영어 지원
- 라이트 모드 및 다크 모드 지원
- 회원가입 및 로그인
  - JWT
  - Firebase
    - 구글 소셜 로그인
  - 이메일 전용 키보드 적용
  - 이메일 저장 가능
  - 로그아웃을 하지 않으면 자동 로그인
- 생체인증 및 기기 잠금화면 앱 잠금 가능
- 일정 추가 버튼을 길게 누르면 자연어 일정 입력 가능 (Quick Add)
- 일정 추가 버튼을 누르면 새로운 일정 폼 실행
  - 달력 날짜 길게 눌러 빠른 일정 추가 가능
- 새로운 일정 폼에 일정 정보를 입력해서 새로운 일정 생성
  - 자주 쓰는 일정 템플릿 빠른 입력 가능 (탭: 즉시 적용 / 길게 누르기: 삭제)
  - 시간 선택 팝업
  - 일정 반복 기능 (매일, 평일, 주, 월 단위)
    - 기본 알림 시간 자동 설정
  - 장소 및 메모 기재 가능
    - 일정의 장소 탭 시 지도 앱에서 바로 확인 가능
  - 할 일 기재 가능
  - 일정 태그 색상 지정 가능
  - 일정 시작 전 푸시 알림 가능
- 일정을 SQLite 데이터베이스에 저장하거나 서버에 저장
  - Drift
  - Provider
- 달력의 날짜를 눌러서 특정 날짜의 일정을 조회
  - 달력 상단 연/월 타이틀 탭 시 빠른 연/월 점프 가능
  - 주 시작 요일 전환 가능 (일요일 / 월요일)
  - 시작 시간순(같으면 종료 시간순)으로 정렬
  - 일정이 있는 날짜에 점 표시
    - 달력 날짜 셀에 다중 컬러 마커 (일정별 카테고리 색상 점 최대 4개)
  - 주 단위 조회 가능 (날짜를 누르면 해당 날짜가 가장 위로 스크롤)
  - 타임라인 조회 가능
  - 달력을 위로 스와이프하면 주 단위, 아래로 스와이프하면 월 단위로 전환
  - 해당 날짜에 몇 개의 일정이 있는지 확인
  - 카테고리 필터링 (색상 태그 및 구글 일정)
  - 중요 일정 D-Day 카운트다운 배지
    - 누르면 월간 일정 통계 리포트 시트 열람 가능
  - 일정 내용 카카오톡 및 메시지 공유 가능
- 등록된 모든 D-Day 일정 모아보는 것 가능
- 키워드 검색 가능
- 구글 캘린더 연동 (읽기 전용)
  - 실시간 조회
  - 3분 간격 자동 새로고침
  - 앱 복귀 자동 새로고침
  - 스케줄 리스트를 아래로 스와이프 해서 새로고침
  - 수동 버튼 동기화
- 지난 시간 일정은 하단으로 이동
- 미완료 일정을 내일로 미루는 것 가능
- 체크박스로 일정 완료 표시 가능 (일정 카드 반투명 및 가로선으로 구분)
  - 이번 달 일정 완료율(달성률) 요약 미니 배지
- 일정 수정 가능
- 일정 정보 클립보드로 복사 가능
- 일정 다른 날로 복제 가능 (바텀 시트 내 버튼 및 스케줄 카드 길게 누르기)
- 하루 일정 전체를 다른 날짜로 복제 가능
- 일정을 오른쪽에서 왼쪽으로 밀어서 삭제
  - 단일 일정
  - 반복 일정 일괄
  - 완료된 일정 한 번에 정리
- 레이턴시가 없는 것처럼 보이게 캐시와 긍정적 응답을 적용
- 일정 백업 및 복원 가능
- 개인정보처리방침 및 오픈소스 라이선스 화면
- 본인 재인증을 포함한 계정 삭제
- AppDialog, AppSnackBar, LoadingOverlay, AppLifecycleObserver 공통 컴포넌트화
