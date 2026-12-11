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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final fillColor = isDark ? darkFieldFillColor : const Color(0xFFF5F6F8);
    final borderColor = isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200;
    final options = <int?, String>{
      null: l10n.reminderNone,
      0: l10n.reminderOnTime,
      10: l10n.reminder10m,
      30: l10n.reminder30m,
      60: l10n.reminder1h,
    };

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