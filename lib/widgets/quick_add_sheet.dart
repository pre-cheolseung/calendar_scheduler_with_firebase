import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/utils/date_formatter.dart';
import 'package:calendar_scheduler/utils/quick_schedule_parser.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';

import 'package:provider/provider.dart';

// 빠른 입력 바텀 시트
// 입력하는 동안 하단에 파싱된 날짜, 시간, 제목 미리보기 배지가 실시간으로 변경
// 엔터 키나 [바로 추가] 버튼을 누르면 즉시 등록
class QuickAddSheet extends StatefulWidget {
  final DateTime baseDate;

  const QuickAddSheet({
    super.key,
    required this.baseDate,
  });

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  final TextEditingController _controller = TextEditingController();
  late QuickParsedSchedule _preview;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _preview = QuickScheduleParser.parse('', baseDate: widget.baseDate);
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {
      _preview = QuickScheduleParser.parse(
        _controller.text,
        baseDate: widget.baseDate,
      );
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty || _isSaving) return;

    final l10n = AppLocalizations.of(context)!;
    setState(() => _isSaving = true);

    try {
      final defaultReminder =
          await NotificationService.instance.getDefaultReminderMinutes();
      final model = _preview.toScheduleModel(
        defaultReminderMinutes: defaultReminder,
      );

      if (!mounted) return;
      final provider = context.read<ScheduleProvider>();
      await provider.createSchedule(schedule: model);

      // 입력된 날짜로 캘린더 이동 및 갱신
      provider.changeSelectedDate(date: model.date);
      await provider.getSchedules(date: model.date);

      if (!mounted) return;
      AppSnackBar.showSuccess(context, l10n.quickAddSuccess);
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, '$e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedColor = isDark ? darkSubTextColor : subTextColor;
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final timeLabel = _preview.isAllDay
        ? l10n.allDayLabel
        : '${_preview.startTime.toString().padLeft(2, '0')}:${_preview.startMinute.toString().padLeft(2, '0')}'
          ' ~ '
          '${_preview.endTime.toString().padLeft(2, '0')}:${_preview.endMinute.toString().padLeft(2, '0')}';

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      padding: EdgeInsets.fromLTRB(20.0, 14.0, 20.0, bottomInset + 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 상단 드래그 핸들
          Center(
            child: Container(
              width: 36.0,
              height: 4.0,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.0),
              ),
            ),
          ),
          const SizedBox(height: 14.0),
          // 타이틀
          Row(
            children: [
              Icon(
                Icons.bolt_rounded,
                color: accentColor,
                size: 20.0,
              ),
              const SizedBox(width: 6.0),
              Text(
                l10n.quickAddTitle,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          // 자연어 한 줄 입력창
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: l10n.quickAddHint,
              hintStyle: TextStyle(color: mutedColor, fontSize: 13.5),
              filled: true,
              fillColor: isDark ? darkFieldFillColor : textFieldFillColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 12.0,
              ),
            ),
          ),
          // 실시간 파싱 미리보기 칩 영역
          if (_controller.text.trim().isNotEmpty) ...[
            const SizedBox(height: 10.0),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 8.0,
              ),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '📅 ${DateFormatter.formatDividerDate(_preview.date, context)}',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '⏰ $timeLabel',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '📝 ${_preview.content}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14.0),
          // 바로 추가 버튼
          ElevatedButton.icon(
            onPressed: (_controller.text.trim().isEmpty || _isSaving)
                ? null
                : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: isDark ? const Color(0xFF121216) : Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 13.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
            ),
            icon: const Icon(
              Icons.bolt_rounded,
              size: 19.0,
            ),
            label: Text(
              l10n.quickAddButton,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}