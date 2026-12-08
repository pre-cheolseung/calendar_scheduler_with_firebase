import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

class CustomTimePicker extends StatelessWidget {
  final String label;   // 라벨 ('Start time', 'End time')
  final int selectedHour;   // 현재 선택된 시간 (0 ~ 24)
  final int selectedMinute;   // 현재 선택된 분 (00, 15, 30, 45)
  final ValueChanged<int> onChanged;   // 시간 선택 완료 시 실행할 콜백
  final ValueChanged<int> onMinuteChanged;   // 분 선택 완료 시 실행할 콜백

  const CustomTimePicker({
    super.key,
    required this.label,
    required this.selectedHour,
    this.selectedMinute = 0,
    required this.onChanged,
    required this.onMinuteChanged,
  });

  static const List<int> _minuteOptions = [0, 15, 30, 45];

  @override
  Widget build(BuildContext context) {
    final formatted =
        '${selectedHour.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')}';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: primaryColor,
            fontSize: 13.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6.0),
        InkWell(
          onTap: () => _showPickerModal(context),
          borderRadius: BorderRadius.circular(12.0),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 12.0,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6F8),
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                color: Colors.grey.shade200,
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatted,   // '00' 고정 대신 선택한 분(00, 15, 30, 45) 표시
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const Icon(
                  Icons.access_time,
                  color: primaryColor,
                  size: 18.0,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 스크롤 휠 시간 선택 팝업 (실시간 반영 + 빈 공간 탭 시 유지)
  void _showPickerModal(BuildContext context) {
    int tempHour = selectedHour;
    int tempMinute = _minuteOptions.contains(selectedMinute) ? selectedMinute : 0;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: 260.0,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(color: subTextColor),
                          ),
                        ),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            onChanged(tempHour);
                            onMinuteChanged(tempHour == 24 ? 0 : tempMinute);
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Done',
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: Row(
                      children: [
                        // 시(Hour) 휠
                        Expanded(
                          child: CupertinoPicker(
                            itemExtent: 36.0,
                            scrollController: FixedExtentScrollController(
                              initialItem: tempHour.clamp(0, 24),
                            ),
                            onSelectedItemChanged: (index) {
                              setModalState(() {
                                tempHour = index;
                                if (tempHour == 24) tempMinute = 0;
                              });
                            },
                            children: List.generate(
                              25,
                              (i) => Center(
                                child: Text(
                                  '${i.toString().padLeft(2, '0')} h',
                                  style: const TextStyle(fontSize: 17.0),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // 분(Minute) 휠 (00, 15, 30, 45)
                        Expanded(
                          child: CupertinoPicker(
                            itemExtent: 36.0,
                            scrollController: FixedExtentScrollController(
                              initialItem: _minuteOptions.indexOf(tempMinute),
                            ),
                            onSelectedItemChanged: (index) {
                              setModalState(() {
                                tempMinute = tempHour == 24
                                    ? 0
                                    : _minuteOptions[index];
                              });
                            },
                            children: _minuteOptions
                                .map(
                                  (m) => Center(
                                    child: Text(
                                      '${m.toString().padLeft(2, '0')} m',
                                      style: const TextStyle(fontSize: 17.0),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}