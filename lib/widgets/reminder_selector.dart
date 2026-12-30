import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';

class ReminderSelector extends StatelessWidget {
  final int? selectedMinutes;
  final ValueChanged<int?> onChanged;

  const ReminderSelector({
    super.key,
    required this.selectedMinutes,
    required this.onChanged,
  });

  // 기본 프리셋(0, 10, 30, 60) 외의 분 단위 값 라벨
  String _formatCustomLabel(AppLocalizations l10n, int minutes) {
    if (minutes % 1440 == 0) {
      return l10n.reminderCustomDays(minutes ~/ 1440);
    }
    if (minutes % 60 == 0) {
      return l10n.reminderCustomHours(minutes ~/ 60);
    }
    return l10n.reminderCustomMinutes(minutes);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final fillColor = isDark ? darkFieldFillColor : const Color(0xFFF5F6F8);
    final borderColor = isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200;
    final l10n = AppLocalizations.of(context)!;

    final baseOptions = <int?, String>{
      null: l10n.reminderNone,
      0: l10n.reminderOnTime,
      10: l10n.reminder10m,
      30: l10n.reminder30m,
      60: l10n.reminder1h,
    };

    // 기본 프리셋에 없는 값(15분, 120분 등)이 선택되어 있다면 시간순 위치에 동적 추가
    final options = <int?, String>{};
    bool insertedCustom = false;
    final hasCustom =
        selectedMinutes != null && !baseOptions.containsKey(selectedMinutes);

    for (final entry in baseOptions.entries) {
      if (hasCustom &&
          !insertedCustom &&
          entry.key != null &&
          selectedMinutes! < entry.key!) {
        options[selectedMinutes] = _formatCustomLabel(l10n, selectedMinutes!);
        insertedCustom = true;
      }
      options[entry.key] = entry.value;
    }
    // 60분보다 큰 값(120분, 1440분 등)은 맨 뒤에 추가
    if (hasCustom && !insertedCustom) {
      options[selectedMinutes] = _formatCustomLabel(l10n, selectedMinutes!);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.reminderLabel,
          style: TextStyle(
            color: accentColor,
            fontSize: 13.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6.0),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: options.entries.map((entry) {
              final isSelected = selectedMinutes == entry.key;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(entry.value),
                  selected: isSelected,
                  selectedColor: accentColor,
                  backgroundColor: fillColor,
                  side: BorderSide(
                    color: isSelected ? accentColor : borderColor,
                  ),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? (isDark ? const Color(0xFF121216) : Colors.white)
                        : (isDark ? Colors.white70 : Colors.black87),
                    fontWeight: FontWeight.w600,
                  ),
                  showCheckmark: false,
                  onSelected: (_) => onChanged(entry.key),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}