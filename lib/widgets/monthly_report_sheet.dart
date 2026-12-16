import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// TodayBanner의 달성률 배지를 탭했을 때 열리는 월간 일정 통계 리포트 바텀 시트
class MonthlyReportSheet extends StatelessWidget {
  final DateTime targetMonth;

  const MonthlyReportSheet({
    super.key,
    required this.targetMonth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedColor = isDark ? darkSubTextColor : subTextColor;
    final isKo = Localizations.localeOf(context).languageCode == 'ko';
    final monthTitle = DateFormat(
      isKo ? 'yyyy년 M월' : 'MMMM yyyy',
      isKo ? 'ko_KR' : 'en_US',
    ).format(targetMonth);

    final stats = context.read<ScheduleProvider>().getMonthlyDetailedStats(targetMonth);
    final remaining = stats.total - stats.completed;
    final percent = stats.total > 0
        ? ((stats.completed / stats.total) * 100).round()
        : 0;

    final activePalette = isDark ? darkScheduleTagColors : scheduleTagColors;
    final tagLabels = [
      l10n.tagPurple,
      l10n.tagBlue,
      l10n.tagMint,
      l10n.tagCoral,
      l10n.tagAmber,
    ];

    // 카테고리 항목 목록 구성 (0개인 카테고리는 생략해 깔끔하게 표시)
    final List<({String label, Color color, int count})> breakdown = [];
    for (int i = 0; i < scheduleTagColors.length; i++) {
      final baseHex = colorToHex(scheduleTagColors[i]);
      final count = stats.categoryCounts[baseHex] ?? 0;
      if (count > 0) {
        breakdown.add((
          label: tagLabels[i],
          color: activePalette[i],
          count: count,
        ));
      }
    }
    if (stats.googleCount > 0) {
      breakdown.add((
        label: 'Google',
        color: isDark ? darkGoogleEventColor : googleEventColor,
        count: stats.googleCount,
      ));
    }
    // 건수가 많은 순서대로 정렬
    breakdown.sort((a, b) => b.count.compareTo(a.count));

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.78,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20.0),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 상단 드래그 핸들 + 닫기 버튼
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 4.0,
                        width: 40.0,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2.0),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(
                            Icons.close,
                            color: mutedColor,
                            size: 21.0,
                          ),
                          padding: const EdgeInsets.all(4.0),
                          constraints: const BoxConstraints(),
                          style: IconButton.styleFrom(
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6.0),
                  // 타이틀 + 달성률 퍼센트
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.monthlyReportTitle(monthTitle),
                        style: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.92)
                              : Colors.black87,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          '$percent%',
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 14.0,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14.0),
                  // 전체 진행률 바
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6.0),
                    child: LinearProgressIndicator(
                      value: stats.total > 0 ? stats.completed / stats.total : 0.0,
                      minHeight: 8.0,
                      backgroundColor: isDark
                          ? darkFieldFillColor
                          : const Color(0xFFEDE8F5),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        percent == 100
                            ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF10B981))
                            : accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  // 3단 요약 카드 (전체 / 완료 / 남은 일정)
                  Row(
                    children: [
                      _buildStatBox(
                        isDark: isDark,
                        label: l10n.reportTotalSchedules,
                        value: '${stats.total}',
                        valueColor: isDark ? Colors.white : Colors.black87,
                        mutedColor: mutedColor,
                      ),
                      const SizedBox(width: 10.0),
                      _buildStatBox(
                        isDark: isDark,
                        label: l10n.reportCompletedSchedules,
                        value: '${stats.completed}',
                        valueColor: isDark
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFF059669),
                        mutedColor: mutedColor,
                      ),
                      const SizedBox(width: 10.0),
                      _buildStatBox(
                        isDark: isDark,
                        label: l10n.reportRemainingSchedules,
                        value: '$remaining',
                        valueColor: accentColor,
                        mutedColor: mutedColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18.0),
                  // 카테고리별 분포 섹션
                  Text(
                    l10n.reportCategoryBreakdown,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  if (breakdown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20.0),
                      child: Center(
                        child: Text(
                          l10n.reportNoData,
                          style: TextStyle(
                            color: mutedColor,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: breakdown.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10.0),
                        itemBuilder: (context, index) {
                          final item = breakdown[index];
                          final ratio = stats.total > 0
                              ? item.count / stats.total
                              : 0.0;
                          final itemPercent = (ratio * 100).round();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 10.0,
                                    height: 10.0,
                                    decoration: BoxDecoration(
                                      color: item.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Expanded(
                                    child: Text(
                                      item.label,
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.white.withValues(alpha: 0.9)
                                            : Colors.black87,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${item.count} ($itemPercent%)',
                                    style: TextStyle(
                                      color: mutedColor,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5.0),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4.0),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6.0,
                                  backgroundColor: isDark
                                      ? darkFieldFillColor
                                      : const Color(0xFFF3F0F7),
                                  valueColor: AlwaysStoppedAnimation<Color>(item.color),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required bool isDark,
    required String label,
    required String value,
    required Color valueColor,
    required Color mutedColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8.0,
          vertical: 12.0,
        ),
        decoration: BoxDecoration(
          color: isDark ? darkFieldFillColor : const Color(0xFFF5F6F8),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200,
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 18.0,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3.0),
            Text(
              label,
              style: TextStyle(
                color: mutedColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}