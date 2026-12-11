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
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final chipBgColor = isDark ? darkFieldFillColor : textFieldFillColor;
    final options = <int?, String>{
      null: l10n.reminderNone,
      0: l10n.reminderOnTime,
      10: l10n.reminder10m,
      30: l10n.reminder30m,
      60: l10n.reminder1h,
    };

    return Row(
      children: [
        Icon(
          Icons.notifications_none_rounded,
          color: mutedTextColor,
          size: 20.0,
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: options.entries.map((entry) {
                final isSelected = selectedMinutes == entry.key;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: isSelected,
                    onSelected: (_) => onChanged(entry.key),
                    selectedColor: accentColor.withValues(alpha: 0.18),
                    backgroundColor: chipBgColor,
                    side: BorderSide(
                      color: isSelected ? accentColor : Colors.transparent,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected ? accentColor : mutedTextColor,
                      fontSize: 12.5,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    visualDensity: VisualDensity.compact,
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}