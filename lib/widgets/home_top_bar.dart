import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/providers/locale_provider.dart';
import 'package:calendar_scheduler/providers/theme_provider.dart';

import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

// 홈 상단 Today 이동 버튼, 일정 검색 바
class HomeTopBar extends StatelessWidget {
  final DateTime selectedDate;
  final CalendarFormat calendarFormat;   // 현재 달력 보기 모드 (월간 및 주간)
  final VoidCallback onTodayPressed;   // 'Today' 버튼 콜백
  final VoidCallback onFormatToggled;   // 모드 전환 버튼 콜백
  final VoidCallback onSearchPressed;   // 일정 검색 버튼 콜백
  final VoidCallback onLogoutPressed;   // 로그아웃 콜백
  final VoidCallback onDeleteAccountPressed;   // 계정 삭제 콜백
  final VoidCallback? onRefreshPressed;   // 구글 새로고침 콜백

  const HomeTopBar({
    super.key,
    required this.selectedDate,
    required this.calendarFormat,
    required this.onTodayPressed,
    required this.onFormatToggled,
    required this.onSearchPressed,
    required this.onLogoutPressed,
    required this.onDeleteAccountPressed,
    this.onRefreshPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final isWeekMode = calendarFormat == CalendarFormat.week;

    // 상단 유틸리티 바 (Today 이동 버튼 + 일정 검색 버튼)
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 4.0,
      ),
      child: Row(
        children: [
          // 선택된 날짜가 오늘이 아닐 때만 'Today' 버튼 표시
          if (!_isToday(selectedDate))
            InkWell(
              onTap: onTodayPressed,
              borderRadius: BorderRadius.circular(20.0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.today,
                      color: accentColor,
                      size: 15.0,
                    ),
                    SizedBox(width: 4.0),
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
          const Spacer(),   // 오른쪽 버튼들을 우측으로 밀어줌
          // 월간 및 주간 전환 버튼
          InkWell(
            onTap: onFormatToggled,
            borderRadius: BorderRadius.circular(20.0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 6.0,
              ),
              decoration: BoxDecoration(
                // 라이트 -> 연보라그레이, 다크 -> 다크차콜
                color: isDark ? const Color(0xFF26262E) : surfaceColor,
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isWeekMode ? Icons.calendar_view_month : Icons.calendar_view_week,
                    size: 15.0,
                    color: accentColor,
                  ),
                  const SizedBox(width: 4.0),
                  Text(
                    isWeekMode ? l10n.monthView : l10n.weekView,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : subTextColor,   // 라이트 -> 짙은 회색, 다크 -> 밝은 흰색
                      fontSize: 13.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4.0),
          // 구글 새로고침 버튼
          if (onRefreshPressed != null)
            IconButton(
              onPressed: onRefreshPressed,
              visualDensity: VisualDensity.compact,
              tooltip: l10n.syncGoogleCalendarTooltip,
              icon: Icon(
                Icons.sync_rounded,
                color: accentColor,
                size: 22.0,
              ),
            ),
          // 일정 검색 버튼
          IconButton(
            onPressed: onSearchPressed,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.search,
              color: mutedTextColor,
            ),
            tooltip: l10n.searchSchedulesTooltip,
          ),
          // 계정 메뉴 버튼 (테마 전환 + 로그아웃 + 계정 삭제)
          PopupMenuButton<String>(
            color: Theme.of(context).cardColor,
            menuPadding: EdgeInsets.zero,   // 메뉴 팝업 위아래 기본 8px 여백 완전 제거
            icon: Icon(
              Icons.account_circle_outlined,
              color: mutedTextColor,
              size: 22.0,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
              side: BorderSide(color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200,),
            ),
            tooltip: l10n.accountTooltip,
            onSelected: (value) {
              if (value == 'theme') {
                final themeProvider = context.read<ThemeProvider>();
                final nextMode = switch (themeProvider.themeMode) {
                  ThemeMode.system => ThemeMode.light,
                  ThemeMode.light => ThemeMode.dark,
                  ThemeMode.dark => ThemeMode.system,
                };
                themeProvider.setThemeMode(nextMode);
              } else if (value == 'language') {
                final localeProvider = context.read<LocaleProvider>();
                final isKo = localeProvider.isKorean(context);
                localeProvider.setLocale(
                  isKo ? const Locale('en') : const Locale('ko'),
                );
              } else if (value == 'logout') {
                onLogoutPressed();
              } else if (value == 'delete') {
                onDeleteAccountPressed();
              }
            },
            itemBuilder: (context) {
              final currentMode = context.read<ThemeProvider>().themeMode;
              final (themeIcon, themeLabel) = switch (currentMode) {
                ThemeMode.system => (Icons.brightness_auto_rounded, l10n.themeSystem),
                ThemeMode.light => (Icons.light_mode_rounded, l10n.themeLight),
                ThemeMode.dark => (Icons.dark_mode_rounded, l10n.themeDark),
              };

              return [
                PopupMenuItem(
                  value: 'theme',
                  height: 44.0,
                  child: Row(
                    children: [
                      Icon(
                        themeIcon,
                        color: accentColor,
                        size: 18.0,
                      ),
                      const SizedBox(width: 8.0),
                      Text(themeLabel),
                    ],
                  ),
                ),
                const PopupMenuDivider(height: 1),
                PopupMenuItem(
                  value: 'language',
                  height: 44.0,
                  child: Row(
                    children: [
                      Icon(
                        Icons.language_rounded,
                        color: accentColor,
                        size: 18.0,
                      ),
                      const SizedBox(width: 8.0),
                      Text(l10n.languageLabel),
                    ],
                  ),
                ),
                const PopupMenuDivider(height: 1),
                PopupMenuItem(
                  value: 'logout',
                  height: 44.0,
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout,
                        color: mutedTextColor,
                        size: 18.0,
                      ),
                      SizedBox(width: 8.0),
                      Text(l10n.logout),
                    ],
                  ),
                ),
                const PopupMenuDivider(height: 1),
                PopupMenuItem(
                  value: 'delete',
                  height: 44.0,
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_remove_outlined,
                        color: errorColor,
                        size: 18.0,
                      ),
                      SizedBox(width: 8.0),
                      Text(
                        l10n.deleteAccount,
                        style: TextStyle(
                          color: errorColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
}