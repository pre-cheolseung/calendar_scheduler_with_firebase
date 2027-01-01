import 'dart:async';   // Timer 사용

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/auth_provider.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/account_dialog_helper.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_lifecycle_observer.dart';
import 'package:calendar_scheduler/widgets/app_lock_gate.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/category_filter_bar.dart';
import 'package:calendar_scheduler/widgets/daily_timeline_view.dart';
import 'package:calendar_scheduler/widgets/dday_list_sheet.dart';
import 'package:calendar_scheduler/widgets/home_top_bar.dart';
import 'package:calendar_scheduler/widgets/loading_overlay.dart';
import 'package:calendar_scheduler/widgets/main_calendar.dart';
import 'package:calendar_scheduler/widgets/quick_add_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_item_tile.dart';
import 'package:calendar_scheduler/widgets/schedule_search_sheet.dart';
import 'package:calendar_scheduler/widgets/today_banner.dart';
import 'package:calendar_scheduler/widgets/weekly_schedule_list.dart';

import 'package:provider/provider.dart';   // Provider 호출
import 'package:table_calendar/table_calendar.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<String, GlobalKey> _scheduleItemKeys = {};   // 스케줄 카드 키
  CalendarFormat _calendarFormat = CalendarFormat.month;   // Default: 월간 달력(month), 전환 시 주간 달력(week)
  bool _isTimelineView = false;   // 현재 일간 타임라인 뷰 여부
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
    // 달력 모드
    final currentViewMode = _isTimelineView
        ? 'timeline'
        : (_calendarFormat == CalendarFormat.week ? 'week' : 'month');
    final isWeekMode = !_isTimelineView && _calendarFormat == CalendarFormat.week;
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
          child: AppLockGate(
            child: Scaffold(
              resizeToAvoidBottomInset: false,   // 바텀 시트에서 키보드가 올라올 때 오버플로우 나는 현상 원천 차단
              // 새 일정 버튼 (탭: 전체 입력 바텀 시트 / 길게 누르기: 빠른 자연어 입력 시트)
              floatingActionButton: GestureDetector(
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (_) => QuickAddSheet(baseDate: selectedDate),
                  );
                },
                child: FloatingActionButton(
                  backgroundColor: accentColor,
                  onPressed: () => _openScheduleSheet(selectedDate),
                  child: Icon(
                    Icons.add,
                    color: isDark ? const Color(0xFF121216) : Colors.white,
                  ),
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
                      onTodayPressed: () {
                        final today = RepeatDateHelper.normalizeDate(DateTime.now());
                        onDaySelected(today, today, context);
                      },
                      viewMode: currentViewMode,
                      onViewModeChanged: (mode) {
                        setState(() {
                          if (mode == 'month') {
                            _isTimelineView = false;
                            _calendarFormat = CalendarFormat.month;
                          } else if (mode == 'week') {
                            _isTimelineView = false;
                            _calendarFormat = CalendarFormat.week;
                          // 시간표 공간을 넓게 확보하기 위해 주간 1줄로 자동 전환
                          } else if (mode == 'timeline') {
                            _isTimelineView = true;
                            _calendarFormat = CalendarFormat.week;
                          }
                        });
                      },
                      onRefreshPressed: isGoogleUser ? _onRefreshGoogle : null,
                      onDdayPressed: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (_) => DdayListSheet(
                            onSelectSchedule: (targetSchedule) async {
                              final targetDate = RepeatDateHelper.normalizeDate(targetSchedule.date);
                              if (targetDate.month != selectedDate.month ||
                                  targetDate.year != selectedDate.year) {
                                await provider.getSchedulesForMonth(targetDate);
                              }
                              if (!mounted) return;
                              onDaySelected(targetDate, targetDate, context);
                              _scrollToSchedule(targetSchedule.id);
                            },
                          ),
                        );
                      },
                      onSearchPressed: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (_) => const ScheduleSearchSheet(),
                        );
                      },
                      // 로그아웃 실행 후 안내 스낵바 표시 및 로그인 화면(AuthScreen)으로 복귀
                      onLogoutPressed: () => AccountDialogHelper.confirmAndLogout(context),
                      onDeleteAccountPressed: () => AccountDialogHelper.confirmAndDeleteAccount(
                        context,
                        onLoadingStart: () => setState(() => _isLoading = true),
                        onLoadingEnd: () {
                          if (mounted) setState(() => _isLoading = false);
                        },
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onVerticalDragEnd: (details) {
                        final velocity = details.primaryVelocity ?? 0;
                        // 위로 빠르게 스와이프 (월간 -> 주간)
                        if (velocity < -250 && _calendarFormat == CalendarFormat.month) {
                          setState(() {
                            _calendarFormat = CalendarFormat.week;
                          });
                        }
                        // 아래로 빠르게 스와이프 (주간 -> 월간)
                        else if (velocity > 250 && _calendarFormat == CalendarFormat.week) {
                          setState(() {
                            _calendarFormat = CalendarFormat.month;
                            _isTimelineView = false;
                          });
                        }
                      },
                      child: Column(
                        children: [
                          // 달력 위젯 (일정이 있는 날짜에 마커 점 표시 + 월간 5줄 및 주간 1줄 전환 지원)
                          MainCalendar(
                            selectedDate: selectedDate,   // 선택된 날짜를 전달
                            calendarFormat: _calendarFormat,
                            onFormatChanged: (format) {
                              setState(() {
                                _calendarFormat = format;
                                if (format == CalendarFormat.month) {
                                  _isTimelineView = false;   // 달력 스와이프로 월간을 펼치면 리스트 보기로 자연스럽게 복귀
                                }
                              });
                            },
                            // 날짜가 선택될 때마다 실행할 함수
                            onDaySelected: (selectedDate, focusedDate) =>
                              onDaySelected(selectedDate, focusedDate, context),
                            // 달력 날짜를 길게 누를 때마다 실행할 함수 (새 일정 등록 바텀 시트 호출)
                            onDayLongPressed: (longPressedDate, focusedDate) {
                              HapticFeedback.vibrate();   // 안드로이드 및 iOS 표준 진동 피드백
                              if (longPressedDate.month != selectedDate.month) {
                                provider.getSchedulesForMonth(longPressedDate);
                              }
                              onDaySelected(longPressedDate, focusedDate, context);
                              _openScheduleSheet(longPressedDate);
                            },
                            // 달력을 좌우로 넘겨 다른 달로 이동할 때도 해당 월 전체 일정 수신
                            onPageChanged: (focusedDay) {
                              provider.getSchedulesForMonth(focusedDay);
                              // 주간 모드일 때는 주를 넘기는 즉시 해당 주로 선택 날짜도 함께 이동
                              if (_calendarFormat == CalendarFormat.week) {
                                onDaySelected(focusedDay, focusedDay, context);
                              // 월간 모드일 때:
                              } else {
                                // 이미 onDaySelected로 해당 월의 특정 날짜(지난달/다음달 흐린 날짜)를 눌러 넘어온 경우 그 날짜 유지
                                if (provider.selectedDate.year == focusedDay.year &&
                                    provider.selectedDate.month == focusedDay.month) {
                                  return;
                                }
                                // 좌우 스와이프나 화살표 버튼으로 월을 넘긴 경우: 오늘이 속한 달이면 오늘, 다른 달이면 1일 자동 선택
                                final now = DateTime.now();
                                final targetDay = (focusedDay.year == now.year &&
                                        focusedDay.month == now.month)
                                    ? DateTime.utc(now.year, now.month, now.day)
                                    : DateTime.utc(focusedDay.year, focusedDay.month, 1);
                                onDaySelected(targetDay, targetDay, context);
                              }
                            },
                            // 달력 상단 연/월 타이틀 탭 시 빠른 연/월 점프
                            onMonthJump: (pickedMonth) {
                              final now = DateTime.now();
                              final targetDay = (pickedMonth.year == now.year &&
                                      pickedMonth.month == now.month)
                                  ? DateTime.utc(now.year, now.month, now.day)
                                  : DateTime.utc(pickedMonth.year, pickedMonth.month, 1);

                              provider.getSchedulesForMonth(targetDay);
                              onDaySelected(targetDay, targetDay, context);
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
                            count: filteredSchedules.length,   // 일정 개수 입력
                            showCopyButton: !isWeekMode,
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    // 카테고리 필터 위젯 (완료 일정이 있으면 맨 앞에 '완료 정리' 칩 자동 표시)
                    CategoryFilterBar(
                      selectedFilter: _selectedFilter,
                      showGoogleFilter: isGoogleUser,
                      onFilterChanged: (filter) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                      onClearCompletedPressed: schedules.any((s) => s.isDone)
                          ? () => _onClearCompletedPressed(
                              context,
                              provider,
                              selectedDate,
                              schedules,
                              )
                          : null,
                    ),
                    const SizedBox(height: 8.0),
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
    final accentColor = isDark ? darkPrimaryColor : primaryColor;

    // 타임라인 모드일 경우 월간 및 주간 구분 없이 선택 날짜의 24시간 시간표 표시 (상단 카테고리 필터까지 자동 반영)
    if (_isTimelineView) {
      return DailyTimelineView(
        selectedDate: selectedDate,
        schedules: schedules,
      );
    }

    // 타임라인이 아니면서 주간 모드일 때 이번 주 7일 그룹 리스트 표시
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
              AppLocalizations.of(context)!.noSchedulesForDay,
              style: TextStyle(
                color: accentColor,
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
        final itemKey = _scheduleItemKeys.putIfAbsent(
          schedule.id,
          () => GlobalKey(),
        );
        return Container(
          key: itemKey,
          // 해당 날짜의 일정 카드 리스트
          child: ScheduleItemTile(
            schedule: schedule,
            targetDate: selectedDate,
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

  // 구글 캘린더 수동 동기화 공통 함수 (상단 버튼 및 당겨서 새로고침)
  Future<void> _onRefreshGoogle() async {
    final isGoogleUser = context.read<AuthProvider>().isGoogleUser;
    if (!isGoogleUser) return;

    final provider = context.read<ScheduleProvider>();
    final success = await provider.refreshGoogleEventsForMonth(
      provider.selectedDate,
    );
    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, AppLocalizations.of(context)!.googleCalendarSynced);
    }
  }

  // 특정 일정 카드가 리스트 최상단에 오도록 자동 스크롤
  void _scrollToSchedule(String scheduleId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetContext = _scheduleItemKeys[scheduleId]?.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: 0.0,   // 해당 날짜 헤더가 리스트 최상단에 오도록 정렬
        );
      }
    });
  }

  // 새 일정 등록 바텀 시트 호출
  void _openScheduleSheet(DateTime targetDate) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      isScrollControlled: true,
      builder: (_) => ScheduleBottomSheet(
        selectedDate: targetDate,
      ),
    );
  }

  // 완료 일정 정리 확인 다이얼로그
  Future<void> _onClearCompletedPressed(
    BuildContext context,
    ScheduleProvider provider,
    DateTime date,
    List<ScheduleModel> daySchedules,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final l10n = AppLocalizations.of(context)!;

    final completedAll = daySchedules.where((s) => s.isDone).toList();
    if (completedAll.isEmpty) return;

    final googleCompletedCount =
        completedAll.where((s) => s.id.startsWith('google_')).length;
    final appCompletedCount = completedAll.length - googleCompletedCount;

    // 구글 완료 일정만 있고 앱 완료 일정이 0개라면 기본 체크 상태를 true로, 섞여 있으면 안전하게 false로 시작
    bool includeGoogle = appCompletedCount == 0 && googleCompletedCount > 0;

    final confirmed = await AppDialog.showDanger(
      context,
      title: l10n.clearCompletedTitle,
      confirmText: l10n.clearCompleted,
      contentWidget: StatefulBuilder(
        builder: (context, setDialogState) {
          final targetCount = includeGoogle
              ? completedAll.length
              : appCompletedCount;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.clearCompletedMessage(targetCount),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: mutedTextColor,
                  fontSize: 14.0,
                  height: 1.4,
                ),
              ),
              if (googleCompletedCount > 0) ...[
                const SizedBox(height: 12.0),
                InkWell(
                  onTap: appCompletedCount == 0
                      ? null    // 구글 완료 일정만 있을 때는 체크 해제 방지
                      : () => setDialogState(() {
                            includeGoogle = !includeGoogle;
                          }),
                  borderRadius: BorderRadius.circular(8.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 22.0,
                          height: 22.0,
                          child: Checkbox(
                            value: includeGoogle,
                            activeColor: accentColor,
                            onChanged: appCompletedCount == 0
                                ? null
                                : (val) => setDialogState(() {
                                      includeGoogle = val ?? false;
                                    }),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Flexible(
                          child: Text(
                            l10n.includeGoogleEvents(googleCompletedCount),
                            style: TextStyle(
                              fontSize: 13.0,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );

    if (confirmed != true || !context.mounted) return;

    setState(() => _isLoading = true);
    try {
      await provider.clearCompletedSchedules(
        date: date,
        includeGoogle: includeGoogle,
      );
      if (!context.mounted) return;
      AppSnackBar.showSuccess(context, l10n.completedCleared);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}