# Calendar Scheduler

An app for saving and viewing schedules by date and time.

- Flutter 3.47.7
- Dart 3.13.5

## Preparation

- Table Calendar plugin
- SQL, SQLite and Drift plugin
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
- SQLite
  - Basic SQL commands
- Drift
- Code Generation
- StreamBuilder
- ListView
- REST API
- Dio
- Provider
- Cache

## Additional Components

- DateFormat

## Plugin

- cloud_firestore: ^7.2.0
- dio: ^5.11.1
- drift: ^2.35.4
- drift_flutter: ^0.3.1
- firebase_auth: ^7.1.0
- firebase_core: ^5.2.0
- flutter_secure_storage: ^11.2.0
- get_it: ^9.3.0
- google_sign_in: ^7.2.0
- http: ^1.6.0
- intl: ^0.20.3
- path: ^1.9.1
- path_provider: ^2.1.6
- provider: ^6.1.5+1
- table_calendar: ^3.3.0
- uuid: ^4.6.0
- build_runner: ^2.17.1
- drift_dev: ^2.35.3
- flutter_lints: ^6.0.0

## Features

- Sign up and log in
  - JWT
  - Firebase
    - Google social login
  - Email-only keyboard applied
  - Email saving available
  - Automatically log in if you do not log out
- Click the Add Schedule button to open a new schedule form
- Create a new event by entering event information in the new form
  - Time selection popup
  - Schedule repetition (daily, weekday, weekly, monthly)
- Store the schedule in an SQLite database or on a server
  - Drift
  - Provider
- Tap a date to view the events for that specific date
  - Sort by start time (if equal, sort by end time)
  - Mark dates with a dot
  - Weekly query
- Check how many events are on the selected dates
- Swipe the schedule from right to left to delete
- Apply caching and positive responses to make it appear as if there is no latency

## 기능

- 회원가입 및 로그인
  - JWT
  - Firebase
    - 구글 소셜 로그인
  - 이메일 전용 키보드 적용
  - 이메일 저장 가능
  - 로그아웃을 하지 않으면 자동 로그인
- 일정 추가 버튼을 누르면 새로운 일정 폼 실행
- 새로운 일정 폼에 일정 정보를 입력해서 새로운 일정 생성
  - 시간 선택 팝업
  - 일정 반복 기능 (매일, 평일, 주, 월 단위)
- 일정을 SQLite 데이터베이스에 저장하거나 서버에 저장
  - Drift
  - Provider
- 달력의 날짜를 눌러서 특정 날짜의 일정을 조회
  - 시작 시간순(같으면 종료 시간순)으로 정렬
  - 일정이 있는 날짜에 점 표시
  - 주 단위 조회
- 선택한 날짜에 몇 개의 일정이 있는지 확인
- 일정을 오른쪽에서 왼쪽으로 밀어서 삭제
- 레이턴시가 없는 것처럼 보이게 캐시와 긍정적 응답을 적용
