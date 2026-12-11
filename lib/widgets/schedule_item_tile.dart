import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';

import 'package:provider/provider.dart';

// 월간·주간 일정 목록에서 공통으로 사용하는 단일 일정 타일 위젯
// (스와이프 삭제, 반복 일정 삭제 확인, 구글 일정 읽기 전용 안내, 탭 수정, 완료 체크 포함)
class ScheduleItemTile extends StatelessWidget {
  final ScheduleModel schedule;
  final DateTime targetDate;

  const ScheduleItemTile({
    super.key,
    required this.schedule,
    required this.targetDate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<ScheduleProvider>();
    final isGoogleEvent = schedule.id.startsWith('google_');
    bool deleteAll = false;

    return Dismissible(
      key: ValueKey(schedule.id),   // 유니크한 키 값
      direction: DismissDirection.endToStart,   // 밀기 방향 (오른쪽에서 왼쪽)
      // 삭제 전 구글 일정 여부 및 반복 일정 여부 확인
      confirmDismiss: (DismissDirection direction) async {
        if (isGoogleEvent) {
          AppSnackBar.showInfo(context, l10n.googleEventReadOnly);
          return false;   // 카드가 삭제되지 않고 원래 자리로 복귀
        }
        if (!provider.hasMatchingSchedules(schedule)) {
          deleteAll = false;
          return true;
        }

        final result = await AppDialog.showThreeOptions<String>(
          context,
          title: l10n.deleteScheduleTitle,
          content: l10n.deleteRecurringContent,
          firstOptionText: l10n.deleteThisOnly,
          firstOptionValue: 'Single',
          secondOptionText: l10n.deleteAllRecurring,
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
            date: targetDate,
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
            color: errorColor,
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
            if (isGoogleEvent) {
              AppSnackBar.showInfo(
                context,
                l10n.googleEventReadOnly,
              );
              return;
            }
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isDismissible: true,
              isScrollControlled: true,
              builder: (_) => ScheduleBottomSheet(
                selectedDate: targetDate,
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
            tagColor: isGoogleEvent
                ? (isDark ? darkGoogleEventColor : googleEventColor)
                : hexToColor(schedule.colorHex, isDark: isDark),
            isGoogleEvent: isGoogleEvent,
            hasReminder: schedule.reminderMinutes != null,
            isDone: schedule.isDone,
            onToggleDone: () => provider.toggleScheduleDone(schedule),
          ),
        ),
      ),
    );
  }
}