import 'dart:async';   // Timer 사용

import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/auth_provider.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/screens/auth_screen.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_lifecycle_observer.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/category_filter_bar.dart';
import 'package:calendar_scheduler/widgets/home_top_bar.dart';
import 'package:calendar_scheduler/widgets/loading_overlay.dart';
import 'package:calendar_scheduler/widgets/main_calendar.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';
import 'package:calendar_scheduler/widgets/schedule_search_sheet.dart';
import 'package:calendar_scheduler/widgets/today_banner.dart';
import 'package:calendar_scheduler/widgets/weekly_schedule_list.dart';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';   // Provider 호출
import 'package:table_calendar/table_calendar.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;   // 기본값은 월간 달력(month), 전환 시 주간 달력(week)
  bool _isLoading = false;   // 탈퇴 처리 중 로딩 상태 변수
  String? _selectedFilter;   // 카테고리 필터 상태 변수
  Timer? _syncTimer;   // 3분 주기 구글 캘린더 자동 동기화 타이머

  @override
  void initState() {
    super.initState();
    // 구글 로그인 유저일 때만 3분 주기 자동 동기화 타이머 작동
    if (context.read<AuthProvider>().isGoogleUser) {
      _syncTimer = Timer.periodic(const Duration(minutes: 3), (_) {
        if (!mounted) return;
        final provider = context.read<ScheduleProvider>();
        provider.refreshGoogleEventsForMonth(
          provider.selectedDate,
          isAuto: true,
        );
      });
    }
  }

  @override
  void dispose() {
    _syncTimer?.cancel();   // 화면이 닫힐 때 메모리 누수 방지를 위해 타이머 정리
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final provider = context.watch<ScheduleProvider>();   // Provider 변경이 있을 때마다 build 함수 재실행
    final isGoogleUser = context.watch<AuthProvider>().isGoogleUser;   // Provider 변경이 있을 때마다 build 함수 재실행
    final selectedDate = provider.selectedDate;   // 선택된 날짜
    final schedules = provider.cache[selectedDate] ?? [];   // 선택된 날짜에 해당되는 일정들
    final isWeekMode = _calendarFormat == CalendarFormat.week;
    // 주간 모드일 때는 이번 주 7일 중 현재 필터에 맞는 일정 개수를 합산
    final weekTotalCount = RepeatDateHelper.getWeekDays(selectedDate).fold<int>(
      0,
      (sum, day) =>
          sum +
          (provider.cache[day] ?? [])
              .where((s) => CategoryFilterBar.matchesFilter(s, _selectedFilter))
              .length,
    );
    // 선택된 필터에 따라 일정 목록 필터링 (월간 및 주간 공용)
    final filteredSchedules = schedules
        .where((s) => CategoryFilterBar.matchesFilter(s, _selectedFilter))
        .toList();

    return Stack(
      children: [
        // 사용자가 다른 앱이나 홈 화면으로 나갔다가 다시 우리 앱으로 돌아오는 순간을 감지
        AppLifecycleObserver(
          onResumed: () {
            provider.getSchedules(date: provider.selectedDate);   // 시간이 지난 일정 정렬 즉시 갱신
            if (!isGoogleUser) return;
            // 구글 캘린더 일정만 단독으로 새로고침
            provider.refreshGoogleEventsForMonth(
              provider.selectedDate,
              isAuto: true,
            );
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,   // 바텀 시트에서 키보드가 올라올 때 오버플로우 나는 현상 원천 차단
            // 새 일정 버튼
            floatingActionButton: FloatingActionButton(
              backgroundColor: accentColor,
              onPressed: () {
                // BottomSheet 열기
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isDismissible: true,   // 배경을 탭 했을 때 BottomSheet 닫기
                  isScrollControlled: true,   // BottomSheet의 높이를 화면의 최대 높이로 정의하고 스크롤 가능하게 변경
                  builder: (_) => ScheduleBottomSheet(
                    selectedDate: selectedDate,   // 선택된 날짜를 전달
                  ),
                );
              },
              child: Icon(
                Icons.add,
                color: isDark ? const Color(0xFF121216) : Colors.white,
              ),
            ),
            // 시스템 UI 피해서 UI 구현
            body: SafeArea(
              // 달력과 리스트를 세로로 배치
              child: Column(
                children: [
                  // 상단 유틸리티 바 (Today 이동 + Month 및 Week 전환 + 일정 검색)
                  HomeTopBar(
                    selectedDate: selectedDate,
                    calendarFormat: _calendarFormat,
                    onTodayPressed: () {
                      final today = RepeatDateHelper.normalizeDate(DateTime.now());
                      onDaySelected(today, today, context);
                    },
                    onFormatToggled: () {
                      setState(() {
                        _calendarFormat = _calendarFormat == CalendarFormat.month
                            ? CalendarFormat.week
                            : CalendarFormat.month;
                      });
                    },
                    onRefreshPressed: isGoogleUser ? _onRefreshGoogle : null,
                    onSearchPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (_) => const ScheduleSearchSheet(),
                      );
                    },
                    // 로그아웃 실행 후 안내 스낵바 표시 및 로그인 화면(AuthScreen)으로 복귀
                    onLogoutPressed: _onLogoutPressed,
                    onDeleteAccountPressed: _onDeleteAccountPressed,
                  ),
                  // 달력 위젯 (일정이 있는 날짜에 마커 점 표시 + 월간 5줄 및 주간 1줄 전환 지원)
                  MainCalendar(
                    selectedDate: selectedDate,   // 선택된 날짜를 전달
                    calendarFormat: _calendarFormat,
                    onFormatChanged: (format) {
                      setState(() {
                        _calendarFormat = format;
                      });
                    },
                    // 날짜가 선택될 때마다 실행할 함수
                    onDaySelected: (selectedDate, focusedDate) =>
                      onDaySelected(selectedDate, focusedDate, context),
                    // 달력을 좌우로 넘겨 다른 달로 이동할 때도 해당 월 전체 일정 수신
                    onPageChanged: (focusedDay) {
                      provider.getSchedulesForMonth(focusedDay);
                      // 주간 모드일 때는 주를 넘기는 즉시 해당 주로 선택 날짜도 함께 이동
                      if (_calendarFormat == CalendarFormat.week) {
                        onDaySelected(focusedDay, focusedDay, context);
                      // 월간 모드일 때는 오늘이 속한 달이면 오늘 날짜, 다른 달이면 그 달의 1일로 자동 선택
                      } else {
                        final now = DateTime.now();
                        final targetDay = (focusedDay.year == now.year &&
                                focusedDay.month == now.month)
                            ? DateTime.utc(now.year, now.month, now.day)
                            : DateTime.utc(focusedDay.year, focusedDay.month, 1);
                        onDaySelected(targetDay, targetDay, context);
                      }
                    },
                    // 해당 날짜 캐시에 일정이 있으면 리스트 반환 (달력에 점 표시)
                    eventLoader: (day) {
                      final normalizedDate = RepeatDateHelper.normalizeDate(day);
                      return provider.cache[normalizedDate] ?? [];
                    },
                  ),
                  const SizedBox(height: 8.0),
                  // 선택 날짜와 해당되는 일정을 보여주는 위젯
                  TodayBanner(
                    selectedDate: selectedDate,
                    count: isWeekMode ? weekTotalCount : filteredSchedules.length,   // 일정 개수 입력
                    onPrevPressed: () {
                      final step = isWeekMode ? 7 : 1;
                      final target = DateTime.utc(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day - step,
                      );
                      if (target.month != selectedDate.month) {
                        provider.getSchedulesForMonth(target);
                      }
                      onDaySelected(target, target, context);
                    },
                    onNextPressed: () {
                      final step = isWeekMode ? 7 : 1;
                      final target = DateTime.utc(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day + step,
                      );
                      if (target.month != selectedDate.month) {
                        provider.getSchedulesForMonth(target);
                      }
                      onDaySelected(target, target, context);
                    },
                  ),
                  const SizedBox(height: 8.0),
                  // 카테고리 필터 위젯
                  CategoryFilterBar(
                    selectedFilter: _selectedFilter,
                    showGoogleFilter: isGoogleUser,
                    onFilterChanged: (filter) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  ),
                  SizedBox(height: 8.0),
                  // 남은 공간을 모두 차지해서 보여주는 일정 위젯
                  Expanded(
                    child: isGoogleUser
                        ? RefreshIndicator(
                            color: accentColor,
                            backgroundColor: Theme.of(context).cardColor,   // 라이트 및 다크 모드 카드 배경색 자동 적용
                            onRefresh: _onRefreshGoogle,
                            child: _buildScheduleList(provider, selectedDate, filteredSchedules),
                          )
                        : _buildScheduleList(provider, selectedDate, filteredSchedules),
                  ),
                ],
              ),
            ),
          ),
        ),
        // 탈퇴 진행 중일 때 전체 화면 터치 차단 + 중앙 로딩 스피너
        if (_isLoading)
          const LoadingOverlay(),
      ],
    );
  }

  // 일정 목록 위젯만 따로 그리는 함수
  Widget _buildScheduleList(
    ScheduleProvider provider,
    DateTime selectedDate,
    List<ScheduleModel> schedules,   // filteredSchedules 포함
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_calendarFormat == CalendarFormat.week) {
      return WeeklyScheduleList(
        selectedDate: selectedDate,
        selectedFilter: _selectedFilter,   // 주간 모드용 필터 전달 확인
      );
    }

    if (schedules.isEmpty) {
      // 일정이 0개여도 아래로 당겨서 새로고침할 수 있도록 ListView로 감쌈
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 120.0),
          Center(
            child: Text(
              'No schedules for this day!',
              style: TextStyle(
                color: isDark ? darkSubTextColor : subTextColor,
                fontSize: 15.0,
              ),
            ),
          ),
        ],
      );
    }

    // 일정이 1~2개뿐이어도 항상 당겨서 새로고침 가능하도록 설정
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 80.0),
      itemCount: schedules.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8.0),
      itemBuilder: (context, index) {
        final schedule = schedules[index];   // 현재 index에 해당되는 일정
        bool deleteAll = false;
        return Dismissible(
          key: ValueKey(schedule.id),   // 유니크한 키 값
          direction: DismissDirection.endToStart,   // 밀기 방향 (오른쪽에서 왼쪽)
          // 삭제 전 구글 일정 여부 및 반복 일정 여부 확인
          confirmDismiss: (DismissDirection direction) async {
            if (schedule.id.startsWith('google_')) {
              AppSnackBar.showInfo(
                context,
                'Google Calendar events are read-only!',
              );
              return false;   // 카드가 삭제되지 않고 원래 자리로 복귀
            }
            if (!provider.hasMatchingSchedules(schedule)) {
              deleteAll = false;
              return true;
            }

            final result = await AppDialog.showThreeOptions<String>(
              context,
              title: 'Delete Schedule',
              content: 'This looks like a recurring schedule!\n'
                  'How would you like to delete it?',
              firstOptionText: 'This only',
              firstOptionValue: 'Single',
              secondOptionText: 'All recurring',
              secondOptionValue: 'All',
            );
            if (result == null) return false;

            deleteAll = (result == 'All');
            return true;
          },
          // 밀었을 때 실행할 함수
          onDismissed: (DismissDirection direction) {
            if (deleteAll) {
              provider.deleteMatchingSchedules(schedule);
            } else {
              provider.deleteSchedule(
                id: schedule.id,
                date: selectedDate,
              );
            }
          },
          // 밀었을 때 뒤편에 보이는 빨간색 삭제 배경
          background: Padding(
            padding: const EdgeInsets.only(
              bottom: 8.0,
              left: 8.0,
              right: 8.0,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFF3B30),   // iOS 표준 시스템 레드
                borderRadius: BorderRadius.circular(8.0),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20.0),
              child: const Icon(
                Icons.delete,
                color: Colors.white,
              ),
            ),
          ),
          // 카드를 탭하면 올라오는 수정 시트
          child: Padding(
            padding: const EdgeInsets.only(
              bottom: 8.0,
              left: 8.0,
              right: 8.0,
            ),
            child: GestureDetector(
              onTap: () {
                if (schedule.id.startsWith('google_')) {
                  AppSnackBar.showInfo(
                    context,
                    'Google Calendar events are read-only!',
                  );
                  return;
                }
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isDismissible: true,
                  isScrollControlled: true,
                  builder: (_) => ScheduleBottomSheet(
                    selectedDate: selectedDate,
                    existingSchedule: schedule,   // 탭한 일정 전달
                  ),
                );
              },
              child: ScheduleCard(
                startTime: schedule.startTime,
                endTime: schedule.endTime,
                startMinute: schedule.startMinute,
                endMinute: schedule.endMinute,
                content: schedule.content,
                location: schedule.location,
                memo: schedule.memo,
                tagColor: schedule.id.startsWith('google_')
                    ? (isDark ? darkGoogleEventColor : googleEventColor)
                    : hexToColor(schedule.colorHex, isDark: isDark),
                isGoogleEvent: schedule.id.startsWith('google_'),
                hasReminder: schedule.reminderMinutes != null,
                isDone: schedule.isDone,
                onToggleDone: () => provider.toggleScheduleDone(schedule),
              ),
            ),
          ),
        );
      },
    );
  }

  // 날짜가 선택될 때마다 실행할 함수
  void onDaySelected(DateTime selectedDate, DateTime focusedDate, BuildContext context,) {
    final provider = context.read<ScheduleProvider>();

    provider.changeSelectedDate(date: selectedDate);
    provider.getSchedules(date: selectedDate);
  }

  // 구글 캘린더 수동 동기화 공통 함수 (상단 버튼 & 당겨서 새로고침)
  Future<void> _onRefreshGoogle() async {
    final isGoogleUser = context.read<AuthProvider>().isGoogleUser;
    if (!isGoogleUser) return;

    final provider = context.read<ScheduleProvider>();
    final success = await provider.refreshGoogleEventsForMonth(
      provider.selectedDate,
    );
    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, 'Google Calendar synced!');
    }
  }

  // 로그아웃 버튼을 누를 때 실행할 함수
  Future<void> _onLogoutPressed() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // await 실행 전에 context에서 필요한 객체들을 미리 꺼냄
    final authProvider = context.read<AuthProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();
    final userEmail = authProvider.userEmail;

    // 로그아웃 확인 다이얼로그 표시
    final shouldLogout = await AppDialog.showDanger(
      context,
      title: 'Log out',
      contentWidget: userEmail != null
          ? Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                style: TextStyle(
                  color: isDark ? darkSubTextColor : subTextColor,
                  fontSize: 14.5,
                  height: 1.5,
                ),
                children: [
                  const TextSpan(
                    text: 'Are you sure you want to log out of\n',
                  ),
                  TextSpan(
                    text: userEmail,
                    style: TextStyle(
                      color: isDark ? darkPrimaryColor : primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const TextSpan(text: '?'),
                ],
              ),
            )
          : null,
      content: userEmail == null ? 'Are you sure you want to log out?' : null,
      confirmText: 'Log out',
    );
    // 사용자가 'Log out'을 눌렀을 때 실제 로그아웃 진행
    if (shouldLogout != true || !mounted) return;

    // 예약된 알림 전체 취소 -> 로그아웃 -> 캐시 초기화 (두 프로바이더 모두 정리)
    await NotificationService.instance.cancelAll();   // 예약된 로컬 알림 모두 취소
    await authProvider.logout();
    if (!mounted) return;

    scheduleProvider.clearCache();
    AppSnackBar.showInfo(context, 'You have been logged out!');

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  // 계정 삭제 버튼을 누를 때 실행할 함수
  Future<void> _onDeleteAccountPressed() async {
    final authProvider = context.read<AuthProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();

    // 탈퇴 최종 확인 경고 팝업
    final confirmed = await AppDialog.showDanger(
      context,
      title: 'Delete Account',
      content: 'All your schedules will be permanently deleted!\n'
          'Are you sure you want to delete your account?',
      confirmText: 'Delete',
    );
    if (confirmed != true || !mounted) return;

    // 이메일 가입자라면 본인 확인용 비밀번호 입력받음
    String? password;
    if (!authProvider.isGoogleUser) {
      password = await AppDialog.showPasswordInput(context);
      if (password == null || password.isEmpty || !mounted) return;
    }

    setState(() => _isLoading = true);

    try {
      // Firestore 일정 먼저 삭제 후 계정 삭제 진행
      await scheduleProvider.deleteAllUserData();
      await authProvider.deleteAccount(password: password);

      if (!mounted) return;
      AppSnackBar.showInfo(context, 'Your account has been deleted!');

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'canceled') return;
      final msg = e.code == 'wrong-password' || e.code == 'invalid-credential'
          ? 'Incorrect password!'
          : 'Failed to delete account! (${e.code})';
      AppSnackBar.showError(context, msg);
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, 'Failed to delete account!');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}