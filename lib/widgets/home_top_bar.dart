import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/providers/locale_provider.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/providers/theme_provider.dart';
import 'package:calendar_scheduler/services/app_lock_service.dart';
import 'package:calendar_scheduler/services/map_service.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';

import 'package:provider/provider.dart';

// 홈 상단 Today 이동 버튼, 일정 검색 바
class HomeTopBar extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onTodayPressed;   // 'Today' 버튼 콜백
  final ValueChanged<String> onViewModeChanged;   // 모드 전환 버튼 콜백
  final VoidCallback? onRefreshPressed;   // 구글 새로고침 콜백
  final VoidCallback onDdayPressed;   // D-Day 모아보기 버튼 콜백
  final VoidCallback onSearchPressed;   // 일정 검색 버튼 콜백
  final VoidCallback onLogoutPressed;   // 로그아웃 콜백
  final VoidCallback onDeleteAccountPressed;   // 계정 삭제 콜백
  final String viewMode;   // 'month', 'week', 'timeline'

  const HomeTopBar({
    super.key,
    required this.selectedDate,
    required this.onTodayPressed,
    required this.onViewModeChanged,
    this.onRefreshPressed,
    required this.onDdayPressed,
    required this.onSearchPressed,
    required this.onLogoutPressed,
    required this.onDeleteAccountPressed,
    required this.viewMode,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final l10n = AppLocalizations.of(context)!;

    // 상단 유틸리티 바 (Today 이동 버튼 + 일정 검색 버튼)
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 4.0,
      ),
      child: Row(
        children: [
          // 좌측: 선택된 날짜가 오늘이 아닐 때만 'Today' 버튼 표시
          if (!_isToday(selectedDate)) ...[
            InkWell(
              onTap: onTodayPressed,
              borderRadius: BorderRadius.circular(20.0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.today_rounded,
                      color: accentColor,
                      size: 15.0,
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      l10n.today,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6.0),
          ],
          // 좌측: 보기 모드 전환 드롭다운 알약 버튼 (월간, 주간, 타임라인)
          PopupMenuButton<String>(
            onSelected: onViewModeChanged,
            color: Theme.of(context).cardColor,
            menuPadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
              side: BorderSide(
                color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200,
              ),
            ),
            itemBuilder: (context) {
              final items = <({String value, IconData icon, String label})>[
                (value: 'month', icon: Icons.calendar_view_month, label: l10n.monthView),
                (value: 'week', icon: Icons.calendar_view_week, label: l10n.weekView),
                (value: 'timeline', icon: Icons.schedule_rounded, label: l10n.timelineView),
              ];
              final entries = <PopupMenuEntry<String>>[];
              for (int i = 0; i < items.length; i++) {
                final item = items[i];
                final selected = viewMode == item.value;
                entries.add(
                  PopupMenuItem<String>(
                    value: item.value,
                    height: 44.0,
                    padding: const EdgeInsets.symmetric(horizontal: 14.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          size: 18.0,
                          color: selected ? accentColor : mutedTextColor,
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: selected ? accentColor : null,
                            fontSize: 13.0,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
                if (i < items.length - 1) {
                  entries.add(const PopupMenuDivider(height: 1));
                }
              }
              return entries;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11.0,
                vertical: 6.0,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF26262E) : surfaceColor,
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    switch (viewMode) {
                      'week' => Icons.calendar_view_week,
                      'timeline' => Icons.schedule_rounded,
                      _ => Icons.calendar_view_month,
                    },
                    color: isDark ? Colors.white70 : subTextColor,
                    size: 15.0,
                  ),
                  const SizedBox(width: 4.0),
                  Text(
                    switch (viewMode) {
                      'week' => l10n.weekView,
                      'timeline' => l10n.timelineView,
                      _ => l10n.monthView,
                    },
                    style: TextStyle(
                      color: isDark ? Colors.white70 : subTextColor,
                      fontSize: 13.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2.0),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    color: isDark ? Colors.white70 : subTextColor,
                    size: 18.0,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),   // 오른쪽 버튼들을 우측으로 밀어줌
          // 우측: 동일 규격 및 동일 컬러 톤 아이콘 4개 통일
          // 구글 새로고침 버튼
          if (onRefreshPressed != null)
            IconButton(
              onPressed: onRefreshPressed,
              visualDensity: VisualDensity.compact,
              tooltip: l10n.syncGoogleCalendarTooltip,
              icon: Icon(
                Icons.sync_rounded,
                color: mutedTextColor,
                size: 21.0,
              ),
            ),
          const SizedBox(width: 4.0),
          // D-Day 모아보기 버튼
          IconButton(
            onPressed: onDdayPressed,
            tooltip: l10n.ddayListTooltip,
            icon: Icon(
              Icons.flag_outlined,
              color: mutedTextColor,
              size: 22.0,
            ),
            padding: const EdgeInsets.all(6.0),
            constraints: const BoxConstraints(),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 4.0),
          // 일정 검색 버튼
          IconButton(
            onPressed: onSearchPressed,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.search,
              color: mutedTextColor,
              size: 23.0,
            ),
            tooltip: l10n.searchSchedulesTooltip,
          ),
          // 계정 메뉴 버튼 (테마 전환 + 로그아웃 + 계정 삭제)
          PopupMenuButton<String>(
            // 팝업 메뉴 박스의 좌우 여백 14px 통일을 위해 불필요한 강제 최소 및 최대 너비 해제
            constraints: const BoxConstraints(),
            color: Theme.of(context).cardColor,
            menuPadding: EdgeInsets.zero,   // 메뉴 팝업 위아래 기본 8px 여백 완전 제거
            icon: Icon(
              Icons.account_circle_outlined,
              color: mutedTextColor,
              size: 22.0,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
              side: BorderSide(color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200),
            ),
            tooltip: l10n.accountTooltip,
            onSelected: (value) async {
              switch (value) {
                case 'language':
                  final localeProvider = context.read<LocaleProvider>();
                  final isKo = localeProvider.isKorean(context);
                  localeProvider.setLocale(
                    isKo ? const Locale('en') : const Locale('ko'),
                  );
                case 'theme':
                  final themeProvider = context.read<ThemeProvider>();
                  final nextMode = switch (themeProvider.themeMode) {
                    ThemeMode.system => ThemeMode.light,
                    ThemeMode.light => ThemeMode.dark,
                    ThemeMode.dark => ThemeMode.system,
                  };
                  themeProvider.setThemeMode(nextMode);
                case 'completion_badge':
                  context.read<ThemeProvider>().toggleCompletionBadge();
                case 'week_start_day':
                  context.read<ThemeProvider>().toggleWeekStartDay();
                case 'briefing':
                  await _onBriefingMenuPressed(context);
                case 'default_reminder':
                  await _onDefaultReminderMenuPressed(context);
                case 'default_map':
                  await _onDefaultMapMenuPressed(context);
                case 'backup':
                  await _onBackupMenuPressed(context);
                case 'restore':
                  await _onRestoreMenuPressed(context);
                case 'app_lock':
                  await _onAppLockMenuPressed(context);
                case 'privacy':
                  _showPrivacyAndInfoDialog(context);
                case 'logout':
                  onLogoutPressed();
                case 'delete':
                  onDeleteAccountPressed();
              }
            },
            itemBuilder: (context) {
              final themeProvider = context.read<ThemeProvider>();
              final (themeIcon, themeLabel) = switch (themeProvider.themeMode) {
                ThemeMode.system => (Icons.brightness_auto_rounded, l10n.themeSystem),
                ThemeMode.light => (Icons.light_mode_rounded, l10n.themeLight),
                ThemeMode.dark => (Icons.dark_mode_rounded, l10n.themeDark),
              };
              final showBadge = themeProvider.showCompletionBadge;
              final startWeekOnMonday = themeProvider.startWeekOnMonday;

              return [
                // 언어 설정
                _buildMenuItem(
                  value: 'language',
                  icon: Icons.language_rounded,
                  iconColor: accentColor,
                  label: l10n.languageLabel,
                ),
                const PopupMenuDivider(height: 1),
                // 테마 설정
                _buildMenuItem(
                  value: 'theme',
                  icon: themeIcon,
                  iconColor: accentColor,
                  label: themeLabel,
                ),
                const PopupMenuDivider(height: 1),
                // 달성률 배지 On/Off
                _buildMenuItem(
                  value: 'completion_badge',
                  icon: showBadge
                      ? Icons.pie_chart_rounded
                      : Icons.pie_chart_outline_rounded,
                  iconColor: accentColor,
                  label: showBadge
                      ? l10n.completionBadgeOn
                      : l10n.completionBadgeOff,
                ),
                const PopupMenuDivider(height: 1),
                // 주 시작 요일 (일요일 / 월요일)
                _buildMenuItem(
                  value: 'week_start_day',
                  icon: Icons.date_range_outlined,
                  iconColor: accentColor,
                  label: startWeekOnMonday
                      ? l10n.weekStartMonday
                      : l10n.weekStartSunday,
                ),
                const PopupMenuDivider(height: 1),
                // 데일리 브리핑
                PopupMenuItem<String>(
                  value: 'briefing',
                  height: 44.0,
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: FutureBuilder<TimeOfDay?>(
                    future: NotificationService.instance.getDailyBriefingTime(),
                    builder: (context, snapshot) {
                      final time = snapshot.data;
                      final timeStr = time == null
                          ? null
                          : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                      return _buildMenuRow(
                        icon: time != null
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                        iconColor: accentColor,
                        label: timeStr != null
                            ? l10n.briefingMenuOn(timeStr)
                            : l10n.briefingMenuOff,
                      );
                    },
                  ),
                ),
                const PopupMenuDivider(height: 1),
                // 기본 알림 시간
                PopupMenuItem<String>(
                  value: 'default_reminder',
                  height: 44.0,
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: FutureBuilder<int?>(
                    future: NotificationService.instance.getDefaultReminderMinutes(),
                    builder: (context, snapshot) {
                      final label = _reminderLabel(l10n, snapshot.data);
                      return _buildMenuRow(
                        icon: Icons.alarm_outlined,
                        iconColor: accentColor,
                        label: l10n.defaultReminderMenu(label),
                      );
                    },
                  ),
                ),
                const PopupMenuDivider(height: 1),
                // 기본 지도 앱
                PopupMenuItem<String>(
                  value: 'default_map',
                  height: 44.0,
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: FutureBuilder<PreferredMapApp?>(
                    future: MapService.instance.getPreferredMap(),
                    builder: (context, snapshot) {
                      final label = MapService.instance.getDisplayName(l10n, snapshot.data);
                      return _buildMenuRow(
                        icon: Icons.map_outlined,
                        iconColor: accentColor,
                        label: l10n.defaultMapMenu(label),
                      );
                    },
                  ),
                ),
                const PopupMenuDivider(height: 1),
                // 일정 백업 (JSON 내보내기)
                _buildMenuItem(
                  value: 'backup',
                  icon: Icons.upload_file_outlined,
                  iconColor: accentColor,
                  label: l10n.backupSchedules,
                ),
                const PopupMenuDivider(height: 1),
                // 일정 복원 (JSON 불러오기)
                _buildMenuItem(
                  value: 'restore',
                  icon: Icons.download_outlined,
                  iconColor: accentColor,
                  label: l10n.restoreSchedules,
                ),
                const PopupMenuDivider(height: 1),
                // 앱 잠금 (생체인증 및 기기 잠금)
                PopupMenuItem<String>(
                  value: 'app_lock',
                  height: 44.0,
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: FutureBuilder<bool>(
                    future: AppLockService.instance.isLockEnabled(),
                    builder: (context, snapshot) {
                      final enabled = snapshot.data ?? false;
                      return _buildMenuRow(
                        icon: enabled ? Icons.lock_rounded : Icons.lock_open_rounded,
                        iconColor: accentColor,
                        label: enabled ? l10n.appLockMenuOn : l10n.appLockMenuOff,
                      );
                    },
                  ),
                ),
                const PopupMenuDivider(height: 1),
                // 앱 정보 및 개인정보
                _buildMenuItem(
                  value: 'privacy',
                  icon: Icons.privacy_tip_outlined,
                  iconColor: accentColor,
                  label: l10n.appInfoAndPrivacy,
                ),
                const PopupMenuDivider(height: 1),
                // 로그아웃
                _buildMenuItem(
                  value: 'logout',
                  icon: Icons.logout,
                  iconColor: mutedTextColor,
                  label: l10n.logout,
                ),
                const PopupMenuDivider(height: 1),
                // 회원 탈퇴
                _buildMenuItem(
                  value: 'delete',
                  icon: Icons.person_remove_outlined,
                  iconColor: errorColor,
                  label: l10n.deleteAccount,
                  textStyle: const TextStyle(
                    color: errorColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.0,
                    letterSpacing: -0.2,
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }

  // 선택된 날짜가 오늘인지 확인하는 함수
  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // 팝업 메뉴 헬퍼 함수
  PopupMenuItem<String> _buildMenuItem({
    required String value,
    required IconData icon,
    required Color iconColor,
    required String label,
    TextStyle? textStyle,
  }) {
    return PopupMenuItem<String>(
      value: value,
      height: 44.0,
      padding: const EdgeInsets.symmetric(horizontal: 14.0),   // 좌우 여백 14px로 통일
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 18.0,
          ),
          const SizedBox(width: 8.0),
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: textStyle ??
                const TextStyle(
                  fontSize: 13.0,
                  letterSpacing: -0.2,
                ),
          ),
        ],
      ),
    );
  }

  // 팝업 메뉴 헬퍼 함수
  Widget _buildMenuRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    Color? textColor,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: iconColor,
          size: 18.0,
        ),
        const SizedBox(width: 8.0),
        Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor,
            fontSize: 13.0,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  // 브리핑 메뉴 함수
  Future<void> _onBriefingMenuPressed(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<ScheduleProvider>();
    final today = RepeatDateHelper.normalizeDate(DateTime.now());
    final todaySchedules = provider.cache[today] ?? [];
    final current = await NotificationService.instance.getDailyBriefingTime();
    if (!context.mounted) return;

    // 꺼져 있을 때 누르면 권한 확인 후 기본 08:00으로 즉시 ON
    if (current == null) {
      final hasPermission = await NotificationService.instance.ensurePermission();
      if (!context.mounted) return;
      if (!hasPermission) {
        final goSettings = await AppDialog.showConfirm(
          context,
          title: l10n.notificationPermissionTitle,
          content: l10n.notificationPermissionContent,
          confirmText: l10n.settings,
        );
        if (goSettings == true) {
          await NotificationService.instance.openNotificationSettings();
        }
        return;
      }

      const defaultTime = TimeOfDay(hour: 8, minute: 0);
      await NotificationService.instance.setDailyBriefing(
        defaultTime,
        todaySchedules,
      );
      if (!context.mounted) return;
      AppSnackBar.showSuccess(context, l10n.briefingEnabledInfo('08:00'));
      return;
    }

    // 이미 켜져 있을 때 누르면 [시간 변경] 및 [알림 끄기] 선택 팝업 표시
    final currentStr =
        '${current.hour.toString().padLeft(2, '0')}:${current.minute.toString().padLeft(2, '0')}';
    final action = await AppDialog.showThreeOptions<String>(
      context,
      title: l10n.briefingDialogTitle,
      content: l10n.briefingDialogContent(currentStr),
      firstOptionText: l10n.briefingChangeTime,
      firstOptionValue: 'change',
      secondOptionText: l10n.briefingTurnOff,
      secondOptionValue: 'off',
    );
    if (!context.mounted || action == null) return;

    if (action == 'off') {
      await NotificationService.instance.disableDailyBriefing();
      if (!context.mounted) return;
      AppSnackBar.showInfo(context, l10n.briefingDisabledInfo);
    } else if (action == 'change') {
      final picked = await showTimePicker(
        context: context,
        initialTime: current,
      );
      if (picked == null || !context.mounted) return;

      await NotificationService.instance.setDailyBriefing(
        picked,
        todaySchedules,
      );
      if (!context.mounted) return;
      final newStr =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      AppSnackBar.showSuccess(context, l10n.briefingEnabledInfo(newStr));
    }
  }

  // 기본 알림 시간 설정
  String _reminderLabel(AppLocalizations l10n, int? minutes) {
    return switch (minutes) {
      0 => l10n.reminderOnTime,
      10 => l10n.reminder10m,
      30 => l10n.reminder30m,
      60 => l10n.reminder1h,
      _ => l10n.reminderNone,
    };
  }

  // 기본 알림 시간 설정 함수
  // 알림 시간을 없음이 아닌 값(0, 10, 30, 60)으로 선택할 때는 알림 권한도 함께 확인해 안전하게 저장
  Future<void> _onDefaultReminderMenuPressed(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final l10n = AppLocalizations.of(context)!;
    final current =
        await NotificationService.instance.getDefaultReminderMinutes();
    if (!context.mounted) return;

    final options = <int, String>{
      -1: l10n.reminderNone,
      0: l10n.reminderOnTime,
      10: l10n.reminder10m,
      30: l10n.reminder30m,
      60: l10n.reminder1h,
    };
    final currentKey = current ?? -1;

    final pickedKey = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          l10n.defaultReminderTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 17.0,
          ),
        ),
        children: options.entries.map((entry) {
          final isSelected = currentKey == entry.key;
          return SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(entry.key),
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 12.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.value,
                  style: TextStyle(
                    color: isSelected
                        ? accentColor
                        : (isDark ? Colors.white70 : Colors.black87),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 15.0,
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_rounded,
                    color: accentColor,
                    size: 20.0,
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );

    if (pickedKey == null || !context.mounted) return;

    // '없음(null)'을 선택했을 때와 다이얼로그 바깥 터치(취소)를 정확히 구분
    final int? newMinutes = pickedKey == -1 ? null : pickedKey;
    if (newMinutes != null) {
      final hasPermission =
          await NotificationService.instance.ensurePermission();
      if (!context.mounted) return;
      if (!hasPermission) {
        final goSettings = await AppDialog.showConfirm(
          context,
          title: l10n.notificationPermissionTitle,
          content: l10n.notificationPermissionContent,
          confirmText: l10n.settings,
        );
        if (goSettings == true) {
          await NotificationService.instance.openNotificationSettings();
        }
        return;
      }
    }

    await NotificationService.instance.setDefaultReminderMinutes(newMinutes);
    if (!context.mounted) return;
    AppSnackBar.showSuccess(
      context,
      l10n.defaultReminderSaved(_reminderLabel(l10n, newMinutes)),
    );
  }

    // 기본 지도 앱 설정 함수
  Future<void> _onDefaultMapMenuPressed(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final l10n = AppLocalizations.of(context)!;
    final current = await MapService.instance.getPreferredMap();
    if (!context.mounted) return;

    // 'ask'는 미설정(매번 선택) 상태를 의미
    final options = <String, String>{
      'ask': l10n.mapAskEveryTime,
      PreferredMapApp.naver.name: l10n.mapNaver,
      PreferredMapApp.kakao.name: l10n.mapKakao,
      PreferredMapApp.google.name: l10n.mapGoogle,
    };
    final currentKey = current?.name ?? 'ask';

    final pickedKey = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          l10n.defaultMapDialogTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark
                ? Colors.white.withValues(alpha: 0.92)
                : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 17.0,
          ),
        ),
        children: options.entries.map((entry) {
          final isSelected = currentKey == entry.key;
          return SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(entry.key),
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 12.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.value,
                  style: TextStyle(
                    color: isSelected
                        ? accentColor
                        : (isDark ? Colors.white70 : Colors.black87),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 15.0,
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_rounded,
                    color: accentColor,
                    size: 20.0,
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );

    if (pickedKey == null || !context.mounted) return;

    final PreferredMapApp? selectedApp = pickedKey == 'ask'
        ? null
        : PreferredMapApp.values.firstWhere((e) => e.name == pickedKey);

    await MapService.instance.setPreferredMap(selectedApp);
    if (!context.mounted) return;
    AppSnackBar.showSuccess(
      context,
      l10n.defaultMapSaved(options[pickedKey]!),
    );
  }

  // 일정 JSON 백업 실행 함수
  Future<void> _onBackupMenuPressed(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final count =
          await context.read<ScheduleProvider>().exportSchedulesToJson();
      if (!context.mounted) return;
      AppSnackBar.showSuccess(context, l10n.backupSuccess(count));
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.showError(context, l10n.authFailedWithCode('$e'));
    }
  }

  // 일정 JSON 복원 실행 함수
  Future<void> _onRestoreMenuPressed(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final count =
          await context.read<ScheduleProvider>().importSchedulesFromJson();
      if (count == null || !context.mounted) return;
      AppSnackBar.showSuccess(context, l10n.restoreSuccess(count));
    } on FormatException {
      if (!context.mounted) return;
      AppSnackBar.showError(context, l10n.restoreInvalidFile);
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.showError(context, l10n.authFailedWithCode('$e'));
    }
  }

  // 앱 잠금 (생체인증 및 기기 잠금) 설정 함수
  Future<void> _onAppLockMenuPressed(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final current = await AppLockService.instance.isLockEnabled();
    if (!context.mounted) return;

    // 끌 때도 본인 인증 후 해제 (보안 강화)
    if (current) {
      final result = await AppLockService.instance.authenticate(
        l10n.appLockDisableReason,
        signInTitle: l10n.appLockUnlockButton,
        cancelButton: l10n.cancel,
      );
      if (!context.mounted) return;
      // 인증에 성공했거나, 중간에 기기 잠금이 해제된 경우에도 앱 잠금을 끌 수 있도록 허용
      if (result == AppLockAuthResult.success ||
          result == AppLockAuthResult.notAvailable) {
        await AppLockService.instance.setLockEnabled(false);
        if (!context.mounted) return;
        AppSnackBar.showInfo(context, l10n.appLockDisabledInfo);
      }
      return;
    }

    // 켤 때 즉시 인증 시도 -> 미등록 상태면 안내 다이얼로그 표시
    final result = await AppLockService.instance.authenticate(
      l10n.appLockEnableReason,
      signInTitle: l10n.appLockUnlockButton,
      cancelButton: l10n.cancel,
    );
    if (!context.mounted) return;

    if (result == AppLockAuthResult.notAvailable) {
      await AppDialog.showConfirm(
        context,
        title: l10n.appLockNotAvailableTitle,
        content: l10n.appLockNotAvailableContent,
        confirmText: l10n.confirm,
      );
      return;
    }

    if (result == AppLockAuthResult.success) {
      await AppLockService.instance.setLockEnabled(true);
      if (!context.mounted) return;
      AppSnackBar.showSuccess(context, l10n.appLockEnabledInfo);
    }
  }

  // 개인정보처리방침 및 오픈소스 라이선스 화면 함수
  void _showPrivacyAndInfoDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedColor = isDark ? darkSubTextColor : subTextColor;
    final l10n = AppLocalizations.of(context)!;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          l10n.privacyPolicyTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 17.5,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 5.0,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Text(
                    'Calendar Scheduler · v1.0.0',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12.0),
                // 개인정보처리방침
                Text(
                  l10n.privacyPolicyBody,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 13.0,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // 오픈소스 라이선스
              showLicensePage(
                context: context,
                applicationName: 'Calendar Scheduler',
                applicationVersion: '1.0.0',
              );
            },
            child: Text(
              l10n.openSourceLicenses,
              style: TextStyle(
                color: accentColor,
                fontWeight: FontWeight.w600,
                fontSize: 13.0,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              l10n.close,
              style: TextStyle(
                color: mutedColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}