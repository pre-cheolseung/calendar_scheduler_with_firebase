import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// 등록된 모든 D-Day 일정을 한눈에 모아보는 바텀 시트
class DdayListSheet extends StatelessWidget {
  final ValueChanged<ScheduleModel> onSelectSchedule;

  const DdayListSheet({
    super.key,
    required this.onSelectSchedule,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedColor = isDark ? darkSubTextColor : subTextColor;
    final l10n = AppLocalizations.of(context)!;
    final isKo = Localizations.localeOf(context).languageCode == 'ko';
    final today = RepeatDateHelper.normalizeDate(DateTime.now());
    final items = context.watch<ScheduleProvider>().getDdaySchedules();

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
                  // 타이틀 + 총 개수 배지
                  Row(
                    children: [
                      Icon(
                        Icons.flag_rounded,
                        color: accentColor,
                        size: 20.0,
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        l10n.ddayListTitle,
                        style: TextStyle(
                          color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
                          fontSize: 18.0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        '${items.length}',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14.0),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 36.0),
                      child: Center(
                        child: Text(
                          l10n.noDdaySchedules,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: mutedColor,
                            fontSize: 13.5,
                            height: 1.5,
                          ),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8.0),
                        itemBuilder: (context, index) {
                          final schedule = items[index];
                          final tagColor = hexToColor(schedule.colorHex, isDark: isDark);
                          final scheduleDate = RepeatDateHelper.normalizeDate(schedule.date);
                          final diff = scheduleDate.difference(today).inDays;
                          final ddayText = diff == 0
                              ? 'D-Day'
                              : (diff > 0 ? 'D-$diff' : 'D+${diff.abs()}');
                          final dateStr = DateFormat(
                            isKo ? 'yyyy. M. d (E)' : 'MMM d, yyyy (E)',
                            isKo ? 'ko_KR' : 'en_US',
                          ).format(schedule.date);

                          return InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                              onSelectSchedule(schedule);
                            },
                            borderRadius: BorderRadius.circular(12.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14.0,
                                vertical: 12.0,
                              ),
                              decoration: BoxDecoration(
                                color: isDark ? darkFieldFillColor : const Color(0xFFF5F6F8),
                                borderRadius: BorderRadius.circular(12.0),
                                border: Border.all(
                                  color: tagColor.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  DdayBadge(
                                    text: ddayText,
                                    color: tagColor,
                                  ),
                                  const SizedBox(width: 12.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          schedule.content,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: isDark
                                                ? Colors.white.withValues(alpha: 0.92)
                                                : Colors.black87,
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3.0),
                                        Text(
                                          dateStr,
                                          style: TextStyle(
                                            color: mutedColor,
                                            fontSize: 12.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: mutedColor,
                                    size: 20.0,
                                  ),
                                ],
                              ),
                            ),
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
}