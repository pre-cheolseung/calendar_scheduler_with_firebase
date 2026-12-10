import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/color_tag_selector.dart';
import 'package:calendar_scheduler/widgets/custom_text_field.dart';
import 'package:calendar_scheduler/widgets/custom_time_picker.dart';
import 'package:calendar_scheduler/widgets/loading_overlay.dart';
import 'package:calendar_scheduler/widgets/reminder_selector.dart';
import 'package:calendar_scheduler/widgets/repeat_selector.dart';
import 'package:calendar_scheduler/widgets/schedule_extra_fields.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// 일정 BottomSheet (생성 및 수정 공용)
class ScheduleBottomSheet extends StatefulWidget {
  final DateTime selectedDate;   // 선택된 날짜 상위 위젯에서 수신
  final ScheduleModel? existingSchedule;   // 수정할 일정 (null이면 새 일정 생성)

  const ScheduleBottomSheet({
    super.key,
    required this.selectedDate,
    this.existingSchedule,
  });

  @override
  State<ScheduleBottomSheet> createState() => _ScheduleBottomSheetState();
}

class _ScheduleBottomSheetState extends State<ScheduleBottomSheet> {
  final GlobalKey<FormState> formKey = GlobalKey();   // 폼 상태를 관리하는 키
  Color _selectedColor = primaryColor;   // 일정 색상 태그
  int? _reminderMinutes;   // 알림 상태 변수 (Default: null = 알림 없음)

  int startTime = 9;   // 시작 시간 저장 변수
  int endTime = 10;   // 종료 시간 저장 변수
  int startMinute = 0;   // 시작 분 저장 변수
  int endMinute = 0;   // 종료 시간 저장 변수
  String? content;   // 일정 내용 저장 변수
  RepeatType _repeatType = RepeatType.none;   // 선택된 일정 반복 주기
  late DateTime _selectedDate;   // 선택된 일정 날짜 (수정 시 날짜 변경 가능)
  late DateTime _repeatEndDate;   // 일정 반복 종료 날짜
  final TextEditingController _locationController = TextEditingController();   // 장소 (선택 사항)
  final TextEditingController _memoController = TextEditingController();   // 상세 메모 (선택 사항)
  bool _isLoading = false;   // 저장 중 로딩 상태 변수

  @override
  void initState() {
    super.initState();

    // 수정 모드일 경우 기존 일정의 시간과 내용을 초깃값으로 세팅
    if (widget.existingSchedule != null) {
      startTime = widget.existingSchedule!.startTime;
      endTime = widget.existingSchedule!.endTime;
      startMinute = widget.existingSchedule?.startMinute ?? 0;
      endMinute = widget.existingSchedule?.endMinute ?? 0;
      content = widget.existingSchedule!.content;
      // 수정 모드일 경우 기존 장소 및 메모를 불러오고, 새 일정이면 빈 칸('')으로 시작
      _locationController.text = widget.existingSchedule?.location ?? '';
      _memoController.text = widget.existingSchedule?.memo ?? '';
      _reminderMinutes = widget.existingSchedule?.reminderMinutes;   // 기존 알림 값 복원
    }

    // 전달받은 날짜를 UTC 자정 기준으로 초기화
    _selectedDate = DateTime.utc(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );

    // 기본 일정 반복 종료일은 선택된 날짜로부터 7일 뒤로 초기화
    _repeatEndDate = DateTime.utc(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day + 7,
    );

    // 기존 일정 색상 태그 복원
    if (widget.existingSchedule?.colorHex != null) {
      _selectedColor = hexToColor(widget.existingSchedule!.colorHex);
    }
  }

  // 메모리 누수 방지
  @override
  void dispose() {
    _locationController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;   // 키보드 높이

    // PopScope로 로딩 중 안드로이드 뒤로가기 버튼 차단
    return PopScope(
      canPop: !_isLoading,
      // BottomSheet 위에서도 SnackBar가 가려지지 않도록 투명 Scaffold로 감쌈
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Builder(
          builder: (scaffoldContext) {
            return Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    // 로딩 중일 때는 바깥 빈 공간 터치로 닫히는 것을 차단하고 아닐 때는 홈 화면으로 복귀
                    onTap: _isLoading ? null : () => Navigator.of(context).pop(),
                  ),
                ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Form(
                      key: formKey,   // Form을 조작하는 키 값
                      autovalidateMode: AutovalidateMode.onUserInteraction,   // 입력하는 즉시 빨간 테두리 해제
                      child: SafeArea(
                        bottom: false,   // Bottom overflowed 경고 방지
                        child: Container(
                          // color 대신 decoration으로 배경색과 상단 둥근 모서리 지정
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,   // 라이트 및 다크 모드 카드 배경색 자동 적용
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
                          ),
                          // 키보드와 UI 공간 확보를 위해 높이를 화면의 64%로 조정
                          // maxHeight와 충돌하지 않도록 min(계산된 높이, 화면의 90%)로 정확히 클램핑
                          height: (MediaQuery.of(context).size.height * 0.64 + bottomInset)
                              .clamp(0.0, MediaQuery.of(context).size.height * 0.9),
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: 16.0,
                              right: 16.0,
                              top: 12.0,
                              // 패딩에 키보드 높이 추가해서 위젯이 전반적으로 상승
                              // 실제 Container가 늘어난 만큼만 정확히 패딩 부여
                              bottom: ((MediaQuery.of(context).size.height * 0.64 + bottomInset)
                                          .clamp(0.0, MediaQuery.of(context).size.height * 0.9) -
                                      MediaQuery.of(context).size.height * 0.64) + 8.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 드래그 핸들 바 + 우측 상단 닫기(X) 버튼
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        height: 4.0,
                                        width: 40.0,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF3A3A46)
                                              : Colors.grey.shade300,
                                          borderRadius: BorderRadius.circular(2.0),
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: IconButton(
                                          onPressed: _isLoading
                                              ? null
                                              : () => Navigator.of(context).pop(),
                                          icon: Icon(
                                            Icons.close,
                                            color: isDark
                                                ? darkSubTextColor
                                                : subTextColor,
                                            size: 22.0,
                                          ),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: SingleChildScrollView(
                                    // 맨 위에서 아래로 당길 때 바텀 시트 닫힘 전달
                                    physics: const ClampingScrollPhysics(),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // 일정 날짜 선택
                                        Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(12.0),
                                            onTap: () async {
                                              final localInitial = DateTime(
                                                _selectedDate.year,
                                                _selectedDate.month,
                                                _selectedDate.day,
                                              );
                                              final picked = await showDatePicker(
                                                context: context,
                                                initialDate: localInitial,
                                                firstDate: DateTime(2000),
                                                lastDate: DateTime(2100),
                                              );
                                              if (picked != null) {
                                                setState(() {
                                                  _selectedDate = DateTime.utc(
                                                    picked.year,
                                                    picked.month,
                                                    picked.day,
                                                  );
                                                  // 반복 종료일이 새 시작일보다 이전이면 +7일로 보정
                                                  if (_repeatEndDate.isBefore(_selectedDate)) {
                                                    _repeatEndDate = DateTime.utc(
                                                      _selectedDate.year,
                                                      _selectedDate.month,
                                                      _selectedDate.day + 7,
                                                    );
                                                  }
                                                });
                                              }
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 14.0,
                                                vertical: 12.0,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? const Color(0xFF252530)
                                                    : const Color(0xFFF6F4F9),
                                                borderRadius: BorderRadius.circular(12.0),
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.calendar_today_rounded,
                                                    size: 18.0,
                                                    color: Theme.of(context).primaryColor,
                                                  ),
                                                  const SizedBox(width: 10.0),
                                                  Text(
                                                    DateFormat('yyyy. MM. dd (E)', 'en_US')
                                                        .format(_selectedDate),
                                                    style: TextStyle(
                                                      fontSize: 14.5,
                                                      fontWeight: FontWeight.w600,
                                                      color: Theme.of(context)
                                                          .textTheme
                                                          .bodyLarge
                                                          ?.color,
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  Icon(
                                                    Icons.chevron_right_rounded,
                                                    size: 20.0,
                                                    color: isDark
                                                        ? darkSubTextColor
                                                        : subTextColor,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12.0),
                                        // 시작 시간 & 종료 시간 선택
                                        Row(
                                          children: [
                                            Expanded(
                                              child: CustomTimePicker(
                                                label: 'Start time',
                                                selectedHour: startTime,
                                                selectedMinute: startMinute,
                                                onChanged: (pickedHour) {
                                                  setState(() {
                                                    startTime = pickedHour;
                                                    // 종료 시각이 시작 시각보다 이르거나 같으면 +1시간 보정
                                                    if (endTime * 60 + endMinute <=
                                                        startTime * 60 + startMinute &&
                                                        startTime < 24) {
                                                      endTime = startTime + 1;
                                                      endMinute = startMinute;
                                                    }
                                                  });
                                                },
                                                onMinuteChanged: (pickedMinute) {
                                                  setState(() {
                                                    startMinute = pickedMinute;
                                                    // 분을 바꿨을 때 종료 시각이 시작 시각보다 이르거나 같아지면 보정
                                                    if (endTime * 60 + endMinute <=
                                                        startTime * 60 + startMinute &&
                                                        startTime < 24) {
                                                      endTime = startTime + 1;
                                                      endMinute = startMinute;
                                                    }
                                                  });
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 16.0),
                                            Expanded(
                                              child: CustomTimePicker(
                                                label: 'End time',
                                                selectedHour: endTime,
                                                selectedMinute: endMinute,
                                                onChanged: (pickedHour) {
                                                  setState(() {
                                                    endTime = pickedHour;
                                                    if (endTime == 24) endMinute = 0;
                                                  });
                                                },
                                                onMinuteChanged: (pickedMinute) {
                                                  setState(() {
                                                    endMinute = endTime == 24 ? 0 : pickedMinute;
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12.0),
                                        // 일정 반복 주기 선택 영역
                                        RepeatSelector(
                                          selectedDate: _selectedDate,
                                          repeatType: _repeatType,
                                          repeatEndDate: _repeatEndDate,
                                          onRepeatTypeChanged: (type) {
                                            setState(() {
                                              _repeatType = type;
                                            });
                                          },
                                          onEndDateChanged: (date) {
                                            setState(() {
                                              _repeatEndDate = date;
                                            });
                                          },
                                        ),
                                        const SizedBox(height: 12.0),
                                        // 일정 내용 입력창
                                        CustomTextField(
                                          label: 'Content',
                                          isTime: false,
                                          // 기존 내용을 미리 입력
                                          initialValue: widget.existingSchedule?.content,
                                          // 저장이 실행되면 content 변수에 텍스트 필드 값 저장
                                          onSaved: (String? val) => content = val,
                                          validator: contentValidator,   // 검증 함수
                                        ),
                                        const SizedBox(height: 12.0),
                                        // 장소 및 메모 선택 입력 위젯
                                        ScheduleExtraFields(
                                          locationController: _locationController,
                                          memoController: _memoController,
                                        ),
                                        const SizedBox(height: 12.0),
                                        // 일정 색상 태그
                                        ColorTagSelector(
                                          selectedColor: _selectedColor,
                                          onColorSelected: (color) {
                                            setState(() {
                                              _selectedColor = color;
                                            });
                                          },
                                        ),
                                        const SizedBox(height: 12.0),
                                        // 알림 시간 선택
                                        ReminderSelector(
                                          selectedMinutes: _reminderMinutes,
                                          onChanged: (minutes) async {
                                            if (minutes == null) {
                                              setState(() => _reminderMinutes = null);
                                              return;
                                            }

                                            final hasPermission = await NotificationService
                                                .instance
                                                .ensurePermission();
                                            if (!context.mounted) return;

                                            if (hasPermission) {
                                              setState(() => _reminderMinutes = minutes);
                                            } else {
                                              final goSettings = await AppDialog.showConfirm(
                                                context,
                                                title: 'Notification Permission',
                                                content: 'Notifications are currently disabled!\n'
                                                    'Would you like to open Settings to enable notifications?',
                                                cancelText: 'Cancel',
                                                confirmText: 'Settings',
                                              );

                                              if (goSettings == true) {
                                                await NotificationService.instance.openNotificationSettings();
                                              }
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12.0),
                                // 저장 및 수정 버튼 (로딩 중 중복 클릭 방지)
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    // 함수에 context 전달
                                    onPressed: _isLoading
                                        ? null
                                        : () => onSavePressed(scaffoldContext),
                                    style: ElevatedButton.styleFrom(
                                      // 버튼 배경색
                                      backgroundColor: isDark
                                          ? darkPrimaryColor
                                          : primaryColor,
                                      // 버튼 글자색
                                      foregroundColor: isDark
                                          ? const Color(0xFF121216)
                                          : Colors.white,
                                      elevation: 0,   // 그림자를 빼서 플랫하고 모던한 느낌
                                      // 입력창과 동일한 12.0 둥근 모서리
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.0),
                                      ),
                                    ),
                                    // 버튼 텍스트 분기 ('Update' vs 'Save')
                                    child: Text(
                                      widget.existingSchedule != null ? 'Update' : 'Save',
                                      style: const TextStyle(
                                        fontSize: 16.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),                // 로딩 중일 때 전체 화면 터치 차단 및 중앙 프로그레스 바 표시
                if (_isLoading) const LoadingOverlay(message: 'Saving schedules...'),
              ],
            );
          },
        ),
      ),
    );
  }

  void onSavePressed(BuildContext context) async {
    FocusScope.of(context).unfocus();   // 저장 버튼을 눌렀을 때 키보드부터 먼저 숨김

    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();

      // debugPrint('startTime: $startTime');   // 시작 시간 출력
      // debugPrint('endTime: $endTime');   // 종료 시간 출력
      // debugPrint('content: $content');   // 내용 출력

      if (endTime * 60 + endMinute <= startTime * 60 + startMinute) {
        AppSnackBar.showError(context, 'End time must be after start time!');
        return;
      }

      // 입력된 장소와 메모 정리 (비어 있으면 null 처리)
      final rawLocation = _locationController.text.trim();
      final rawMemo = _memoController.text.trim();
      final locationValue = rawLocation.isEmpty ? null : rawLocation;
      final memoValue = rawMemo.isEmpty ? null : rawMemo;

      // 로딩 시작 (터치 차단 및 프로그레스 바 표시)
      setState(() {
        _isLoading = true;
      });

      try {
        final provider = context.read<ScheduleProvider>();

        if (widget.existingSchedule != null) {
          if (_repeatType == RepeatType.none) {
            // 반복이 없으면 기존 일정 1개만 수정
            await provider.updateSchedule(
              oldSchedule: widget.existingSchedule!,
              newSchedule: widget.existingSchedule!.copyWith(
                date: _selectedDate,
                startTime: startTime,
                endTime: endTime,
                startMinute: startMinute,
                endMinute: endMinute,
                content: content!,
                location: locationValue,
                memo: memoValue,
                colorHex: colorToHex(_selectedColor),
                reminderMinutes: _reminderMinutes,
              ),
            );
          } else {
            // 반복 선택하면 기존 일정 삭제 후 해당 날짜부터 반복 일정으로 일괄 전환
            await provider.deleteSchedule(
              id: widget.existingSchedule!.id,
              date: widget.existingSchedule!.date,
            );
            await provider.createRepeatedSchedules(
              baseSchedule: ScheduleModel(
                id: 'new_model',   // 임시 ID (어떤 값을 넣어도 서버에서 자동으로 생성된 값으로 대체)
                date: widget.selectedDate,
                startTime: startTime,
                endTime: endTime,
                startMinute: startMinute,
                endMinute: endMinute,
                content: content!,
                location: locationValue,
                memo: memoValue,
                colorHex: colorToHex(_selectedColor),
                reminderMinutes: _reminderMinutes,
              ),
              repeatType: _repeatType,
              endDate: _repeatEndDate,
            );
          }
        } else {
          // 새 일정 생성
          await provider.createRepeatedSchedules(
            baseSchedule: ScheduleModel(
              id: 'new_model',   // 임시 ID (어떤 값을 넣어도 서버에서 자동으로 생성된 값으로 대체)
              date: widget.selectedDate,
              startTime: startTime,
              endTime: endTime,
              startMinute: startMinute,
              endMinute: endMinute,
              content: content!,
              location: locationValue,
              memo: memoValue,
              colorHex: colorToHex(_selectedColor),
              reminderMinutes: _reminderMinutes,
            ),
            repeatType: _repeatType,
            endDate: _repeatEndDate,
          );
        }

        // 비동기 작업 완료 후 위젯이 여전히 화면에 있을 때만 홈 화면으로 복귀
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      } finally {
        // 에러가 발생해 화면이 안 닫혔을 때도 로딩 상태를 안전하게 해제
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  // 시간 검증 함수
  // String? timeValidator(String? val) {
  //   // null이거나 공백 또는 빈 글자인 경우 모두 차단
  //   if (val == null || val.trim().isEmpty) {
  //     return 'Please enter the value!';
  //   }

  //   final number = int.tryParse(val);   // try-catch 없이 안전하게 숫자로 변환

  //   if (number == null) {
  //     return 'Please enter a number!';
  //   }

  //   if (number < 0 || number > 24) {
  //     return 'Please enter 0 ~ 24!';
  //   }
  //   return null;
  // }

  // 내용 검증 함수
  String? contentValidator(String? val) {
    if (val == null || val.isEmpty) {
      return 'Please enter the content!';
    }

    return null;
  }
}

