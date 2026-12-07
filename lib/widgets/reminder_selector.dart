import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

class ReminderSelector extends StatelessWidget {
  final int? selectedMinutes;
  final ValueChanged<int?> onChanged;

  const ReminderSelector({
    super.key,
    required this.selectedMinutes,
    required this.onChanged,
  });

  static const Map<int?, String> _options = {
    null: 'None',
    0: 'On time',
    10: '10m before',
    30: '30m before',
    60: '1h before',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.notifications_none_rounded,
          color: subTextColor,
          size: 20.0,
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _options.entries.map((entry) {
                final isSelected = selectedMinutes == entry.key;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: isSelected,
                    onSelected: (_) => onChanged(entry.key),
                    selectedColor: primaryColor.withValues(alpha: 0.16),
                    backgroundColor: textFieldFillColor,
                    side: BorderSide(
                      color: isSelected ? primaryColor : Colors.transparent,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected ? primaryColor : subTextColor,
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