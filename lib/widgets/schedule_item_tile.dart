import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';

import 'package:provider/provider.dart';

// 월간 및 주간 일정 목록에서 공통으로 사용하는 단일 일정 타일 위젯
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
          onLongPress: () => _onDuplicateSchedule(context, provider),
          child: ScheduleCard(
            displayDate: targetDate,
            startDate: schedule.date,
            endDate: schedule.endDate,
            startTime: schedule.startTime,
            endTime: schedule.endTime,
            startMinute: schedule.startMinute,
            endMinute: schedule.endMinute,
            content: schedule.content,
            checklistTotal: schedule.checklist.length,
            checklistDone: schedule.checklist.where((e) => e.isDone).length,
            location: schedule.location,
            memo: schedule.memo,
            tagColor: isGoogleEvent
                ? (isDark ? darkGoogleEventColor : googleEventColor)
                : hexToColor(schedule.colorHex, isDark: isDark),
            isGoogleEvent: isGoogleEvent,
            hasReminder: schedule.reminderMinutes != null,
            isAllDay: schedule.isAllDay,
            isDone: schedule.isDone,
            ddayText: schedule.ddayTextFor(targetDate),
            onToggleDone: () => provider.toggleScheduleDone(schedule),
            onPostponeTomorrow: schedule.isDone
                ? null
                : () => _onPostponeTomorrow(context, provider),
          ),
        ),
      ),
    );
  }

  // 미완료 일정을 다음 날(+1일) 같은 시간으로 즉시 이동 + 실행 취소 스낵바
  Future<void> _onPostponeTomorrow(
    BuildContext context,
    ScheduleProvider provider,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final nextDate = DateTime.utc(
      targetDate.year,
      targetDate.month,
      targetDate.day + 1,
    );
    final shiftedEndDate = schedule.endDate != null
        ? DateTime.utc(
            schedule.endDate!.year,
            schedule.endDate!.month,
            schedule.endDate!.day + 1,
          )
        : null;
    final movedSchedule = schedule.copyWith(
      date: nextDate,
      endDate: shiftedEndDate,
      repeatType: RepeatType.none,
      repeatEndDate: null,
    );

    await provider.updateSchedule(
      oldSchedule: schedule,
      newSchedule: movedSchedule,
    );

    if (!context.mounted) return;
    final dateLabel = '${nextDate.month}/${nextDate.day}';
    AppSnackBar.showInfo(
      context,
      l10n.postponedToTomorrow(dateLabel),
      onUndo: () {
        // 서버가 새로 발급한 ID가 반영된 최신 내일 일정을 캐시에서 찾아 복원
        final latestMoved = (provider.cache[nextDate] ?? []).firstWhere(
          (e) =>
              e.content == movedSchedule.content &&
              e.startTime == movedSchedule.startTime &&
              e.startMinute == movedSchedule.startMinute &&
              e.endTime == movedSchedule.endTime &&
              e.endMinute == movedSchedule.endMinute,
          orElse: () => movedSchedule,
        );

        provider.updateSchedule(
          oldSchedule: latestMoved,
          newSchedule: schedule,
        );
      },
    );
  }

  // 일정 카드를 길게 눌렀을 때 날짜를 선택해 동일 일정 복제 (바텀 시트 복제 로직과 동일)
  Future<void> _onDuplicateSchedule(
    BuildContext context,
    ScheduleProvider provider,
  ) async {
    HapticFeedback.vibrate();   // 안드로이드 및 iOS 표준 진동 피드백
    final l10n = AppLocalizations.of(context)!;

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(targetDate.year, targetDate.month, targetDate.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !context.mounted) return;

    try {
      await provider.duplicateSchedule(
        source: schedule,
        originalDate: targetDate,
        targetDate: picked,
      );
      if (!context.mounted) return;
      AppSnackBar.showSuccess(context, l10n.scheduleDuplicated);
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.showError(context, '$e');
    }
  }
}