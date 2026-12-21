import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/color_tag_selector.dart';
import 'package:calendar_scheduler/widgets/custom_text_field.dart';
import 'package:calendar_scheduler/widgets/custom_time_picker.dart';
import 'package:calendar_scheduler/widgets/date_picker_card.dart';
import 'package:calendar_scheduler/widgets/loading_overlay.dart';
import 'package:calendar_scheduler/widgets/reminder_selector.dart';
import 'package:calendar_scheduler/widgets/repeat_selector.dart';
import 'package:calendar_scheduler/widgets/schedule_extra_fields.dart';
import 'package:calendar_scheduler/widgets/schedule_template_bar.dart';

import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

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
  final TextEditingController _contentController = TextEditingController();   // 자주 쓰는 일정 템플릿
  bool _isAllDay = false;   // 종일 일정 상태 변수
  bool _isDday = false;   // D-Day 배지 표시 상태 변수
  bool _isLoading = false;   // 저장 중 로딩 상태 변수

  @override
  void initState() {
    super.initState();

    // 전달받은 날짜를 UTC 자정 기준으로 가장 먼저 초기화
    _selectedDate = DateTime.utc(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );

    // 수정 모드일 경우 기존 일정 값 복원
    if (widget.existingSchedule != null) {
      _isAllDay = widget.existingSchedule!.isAllDay;
      startTime = widget.existingSchedule!.startTime;
      endTime = widget.existingSchedule!.endTime;
      startMinute = widget.existingSchedule?.startMinute ?? 0;
      endMinute = widget.existingSchedule?.endMinute ?? 0;
      _repeatType = widget.existingSchedule!.repeatType;
      content = widget.existingSchedule!.content;
      // 수정 모드일 경우 기존 장소 및 메모를 불러오고, 새 일정이면 빈 칸('')으로 시작
      _locationController.text = widget.existingSchedule?.location ?? '';
      _memoController.text = widget.existingSchedule?.memo ?? '';
      _contentController.text = widget.existingSchedule!.content;
      _reminderMinutes = widget.existingSchedule?.reminderMinutes;   // 기존 알림 값 복원
      _isDday = widget.existingSchedule?.isDday ?? false;
    } else {
      _loadDefaultReminder();   // 새 일정 등록 모드일 때 저장된 기본 알림 시간 자동 적용
    }

    // _selectedDate가 준비된 뒤에 반복 종료일 초기화
    // 기본 일정 반복 종료일 설정 (기존 반복 종료일이 있으면 복원, 없으면 +7일)
    if (widget.existingSchedule?.repeatEndDate != null) {
      final savedEnd = widget.existingSchedule!.repeatEndDate!;
      _repeatEndDate = DateTime.utc(savedEnd.year, savedEnd.month, savedEnd.day);
    } else {
      _repeatEndDate = DateTime.utc(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day + 7,
      );
    }

    // 기존 일정 색상 태그 복원
    if (widget.existingSchedule?.colorHex != null) {
      _selectedColor = hexToColor(widget.existingSchedule!.colorHex);
    }
  }

  // 기본 알림 시간 설정
  Future<void> _loadDefaultReminder() async {
    final defaultMinutes =
        await NotificationService.instance.getDefaultReminderMinutes();
    if (!mounted || defaultMinutes == null) return;
    setState(() {
      _reminderMinutes = defaultMinutes;
    });
  }

  // 메모리 누수 방지
  @override
  void dispose() {
    _locationController.dispose();
    _memoController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final activeTagColor = hexToColor(colorToHex(_selectedColor), isDark: isDark);
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;   // 키보드 높이
    // 구글 캘린더에서 불러온 일정은 현재 앱의 5가지 색상 태그나 반복 저장 구조가 없기 때문에,
    // 구글 일정을 수정할 때는 두 위젯만 화면에서 숨기고 제목·날짜·시간·장소·메모·알림만 수정
    final isGoogleEvent = widget.existingSchedule?.id.startsWith('google_') ?? false;

    // PopScope로 로딩 중 안드로이드 뒤로가기 버튼 차단
    return PopScope(
      canPop: !_isLoading,
      child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              // 바깥 배경 터치 시 닫기
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // 로딩 중일 때는 바깥 빈 공간 터치로 닫히는 것을 차단하고 아닐 때는 홈 화면으로 복귀
                  onTap: _isLoading ? null : () => Navigator.of(context).pop(),
                ),
              ),
              // 하단 시트 본체
              Align(
                alignment: Alignment.bottomCenter,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: Container(
                    // 화면 상단 10% 여백 확보 (최대 90% 높이)
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
                    ),
                    // color 대신 decoration으로 배경색과 상단 둥근 모서리 지정
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,   // 라이트 및 다크 모드 카드 배경색 자동 적용
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20.0),
                      ),
                    ),
                    // 키보드 높이(bottomInset)만큼 하단 패딩 부여
                    padding: EdgeInsets.fromLTRB(
                      16.0,
                      12.0,
                      16.0,
                      bottomInset + 16.0,
                    ),
                    // 바깥에 고정 Column을 두지 않고 전체를 단 하나의 SingleChildScrollView로 감쌈
                    // 시트가 드래그로 0px까지 줄어들어도 오버플로우가 물리적으로 불가능함
                    child: Form(
                      key: formKey,   // Form을 조작하는 키 값
                      autovalidateMode: AutovalidateMode.onUserInteraction,   // 입력하는 즉시 빨간 테두리 해제
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 드래그 핸들 바 + 우측 [복사] + [공유] + [닫기(X)] 버튼
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // 좌측: 키보드가 올라왔을 때만 'Done' 버튼 표시
                                if (bottomInset > 0)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton(
                                      onPressed: () => FocusScope.of(context).unfocus(),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        l10n.done,
                                        style: TextStyle(
                                          color: accentColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                // 중앙: 드래그 핸들 바
                                Container(
                                  height: 4.0,
                                  width: 40.0,
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(2.0),
                                  ),
                                ),
                                // 우측: [복사] + [공유] + [닫기(X)] 버튼 배치
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: _isLoading ? null : () => _onCopySchedulePressed(context),
                                        icon: Icon(
                                          Icons.copy_rounded,
                                          color: mutedTextColor,
                                          size: 19.0,
                                        ),
                                        tooltip: l10n.copyScheduleTooltip,
                                        padding: const EdgeInsets.all(4.0),
                                        constraints: const BoxConstraints(),
                                        style: IconButton.styleFrom(
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      ),
                                      const SizedBox(width: 14.0),
                                      IconButton(
                                        onPressed: _isLoading ? null : () => _onShareSchedulePressed(context),
                                        icon: Icon(
                                          Icons.share_outlined,
                                          color: mutedTextColor,
                                          size: 19.0,
                                        ),
                                        tooltip: l10n.shareScheduleTooltip,
                                        padding: const EdgeInsets.all(4.0),
                                        constraints: const BoxConstraints(),
                                        style: IconButton.styleFrom(
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      ),
                                      const SizedBox(width: 14.0),
                                      IconButton(
                                        onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                                        icon: Icon(
                                          Icons.close,
                                          color: mutedTextColor,
                                          size: 21.0,
                                        ),
                                        padding: const EdgeInsets.all(4.0),
                                        constraints: const BoxConstraints(),
                                        style: IconButton.styleFrom(
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // 입력 항목 영역만 Flexible + SingleChildScrollView
                          Flexible(
                            child: SingleChildScrollView(
                              // 맨 위에서 아래로 당길 때 바텀 시트 닫힘 전달
                              physics: const ClampingScrollPhysics(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // 일정 날짜 선택
                                  DatePickerCard(
                                    selectedDate: _selectedDate,
                                    onDateChanged: (newDate) {
                                      setState(() {
                                        _selectedDate = newDate;
                                        // 반복 종료일이 새 시작일보다 이전이면 +7일로 보정
                                        if (_repeatEndDate.isBefore(_selectedDate)) {
                                          _repeatEndDate = DateTime.utc(
                                            _selectedDate.year,
                                            _selectedDate.month,
                                            _selectedDate.day + 7,
                                          );
                                        }
                                      });
                                    },
                                  ),
                                  // 자주 쓰는 일정 템플릿
                                  if (!isGoogleEvent) ...[
                                    const SizedBox(height: 12.0),
                                    ScheduleTemplateBar(
                                      onBuildCurrentTemplate: () {
                                        formKey.currentState?.save();
                                        return ScheduleTemplate(
                                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                                          content: (content ?? '').trim(),
                                          startTime: startTime,
                                          startMinute: startMinute,
                                          endTime: endTime,
                                          endMinute: endMinute,
                                          colorHex: colorToHex(_selectedColor),
                                          location: _locationController.text.trim().isEmpty
                                              ? null
                                              : _locationController.text.trim(),
                                          memo: _memoController.text.trim().isEmpty
                                              ? null
                                              : _memoController.text.trim(),
                                          reminderMinutes: _reminderMinutes,
                                        );
                                      },
                                      onApplyTemplate: (template) {
                                        setState(() {
                                          _isAllDay = false;   // 템플릿 적용 시 시간 일정으로 전환
                                          content = template.content;
                                          startTime = template.startTime;
                                          startMinute = template.startMinute;
                                          endTime = template.endTime;
                                          endMinute = template.endMinute;
                                          _selectedColor = hexToColor(template.colorHex);
                                          _locationController.text = template.location ?? '';
                                          _memoController.text = template.memo ?? '';
                                          _reminderMinutes = template.reminderMinutes;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 12.0),
                                    // 종일 일정 스위치 카드
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14.0,
                                        vertical: 8.0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? darkFieldFillColor
                                            : const Color(0xFFF5F6F8),
                                        borderRadius: BorderRadius.circular(12.0),
                                        border: Border.all(
                                          color: isDark
                                              ? const Color(0xFF3A3A46)
                                              : Colors.grey.shade300,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.wb_sunny_outlined,
                                            color: _selectedColor,
                                            size: 18.0,
                                          ),
                                          const SizedBox(width: 12.0),
                                          Expanded(
                                            child: Text(
                                              l10n.allDayToggle,
                                              style: TextStyle(
                                                color: isDark
                                                    ? Colors.white.withValues(alpha: 0.9)
                                                    : Colors.black87,
                                                fontSize: 14.0,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: 24.0,
                                            child: Transform.scale(
                                              scale: 0.85,
                                              alignment: Alignment.centerRight,
                                              child: Switch.adaptive(
                                                value: _isAllDay,
                                                activeThumbColor: isDark
                                                    ? const Color(0xFF1E1E24)
                                                    : Colors.white,
                                                activeTrackColor: activeTagColor,
                                                onChanged: (val) {
                                                  setState(() {
                                                    _isAllDay = val;
                                                    if (_isAllDay) {
                                                      startTime = 0;
                                                      startMinute = 0;
                                                      endTime = 24;
                                                      endMinute = 0;
                                                    } else if (startTime == 0 && endTime == 24) {
                                                      startTime = 9;
                                                      endTime = 10;
                                                    }
                                                  });
                                                },
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  // 종일 일정이 아닐 때만 시작 시간 & 종료 시간 선택 표시
                                  if (!_isAllDay) ...[
                                    const SizedBox(height: 10.0),
                                    // 시작 시간 & 종료 시간 선택
                                    Row(
                                      children: [
                                        Expanded(
                                          child: CustomTimePicker(
                                            label: l10n.startTimeLabel,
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
                                            label: l10n.endTimeLabel,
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
                                  ],
                                  const SizedBox(height: 10.0),
                                  // 일정 반복 주기 선택 영역
                                  // 구글 캘린더에서 불러온 일정은 현재 앱의 반복 저장 구조가 없음
                                  if (!isGoogleEvent) ...[
                                    RepeatSelector(
                                      selectedDate: _selectedDate,
                                      repeatType: _repeatType,
                                      repeatEndDate: _repeatEndDate,
                                      onRepeatTypeChanged: (type) {
                                        FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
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
                                  ],
                                  const SizedBox(height: 10.0),
                                  // 일정 내용 입력창
                                  CustomTextField(
                                    key: ValueKey('content_${content ?? ''}'),
                                    label: l10n.contentLabel,
                                    isTime: false,
                                    // 기존 내용을 미리 입력
                                    initialValue: content,
                                    // 저장이 실행되면 content 변수에 텍스트 필드 값 저장
                                    onSaved: (String? val) => content = val,
                                    validator: contentValidator,   // 검증 함수
                                  ),
                                  const SizedBox(height: 10.0),
                                  // 장소 및 메모 선택 입력 위젯
                                  ScheduleExtraFields(
                                    locationController: _locationController,
                                    memoController: _memoController,
                                  ),
                                  const SizedBox(height: 10.0),
                                  // 일정 색상 태그
                                  // 구글 캘린더에서 불러온 일정은 현재 앱의 색상 태그 구조가 없음
                                  if (!isGoogleEvent) ...[
                                    ColorTagSelector(
                                      selectedColor: _selectedColor,
                                      onColorSelected: (color) {
                                        FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
                                        setState(() {
                                          _selectedColor = color;
                                        });
                                      },
                                    ),
                                  ],
                                  const SizedBox(height: 10.0),
                                  // 알림 시간 선택
                                  ReminderSelector(
                                    selectedMinutes: _reminderMinutes,
                                    onChanged: (minutes) async {
                                      FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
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
                                          title: l10n.notificationPermissionTitle,
                                          content: l10n.notificationPermissionContent,
                                          cancelText: l10n.cancel,
                                          confirmText: l10n.settings,
                                        );

                                        if (goSettings == true) {
                                          await NotificationService.instance.openNotificationSettings();
                                        }
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 10.0),
                                  // D-Day 카운트다운 배지 표시 토글
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14.0,
                                      vertical: 4.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark ? darkFieldFillColor : const Color(0xFFF5F6F8),
                                      borderRadius: BorderRadius.circular(10.0),
                                      border: Border.all(
                                        color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.flag_outlined,
                                          color: _isDday ? accentColor : mutedTextColor,
                                          size: 18.0,
                                        ),
                                        const SizedBox(width: 10.0),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                l10n.ddayLabel,
                                                style: TextStyle(
                                                  color: isDark ? Colors.white.withValues(alpha: 0.9) : Colors.black87,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                l10n.ddaySubtitle,
                                                style: TextStyle(
                                                  color: mutedTextColor,
                                                  fontSize: 11.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Switch.adaptive(
                                          value: _isDday,
                                          activeTrackColor: accentColor,
                                          onChanged: (val) {
                                            FocusScope.of(context).unfocus();
                                            setState(() => _isDday = val);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16.0),
                                  // 새 일정일 때는 Save 버튼이 꽉 차게,
                                  // 수정 모드일 때는 [Update 버튼 (넓게)] + [복제 아이콘 버튼 (정사각형)] 형태
                                  Row(
                                    children: [
                                      Expanded(
                                        // 저장 및 수정 버튼 (로딩 중 중복 클릭 방지)
                                        child: ElevatedButton.icon(
                                          // 함수에 context 전달
                                          onPressed: _isLoading ? null : () => onSavePressed(context),
                                          style: ElevatedButton.styleFrom(
                                            // 버튼 배경색
                                            backgroundColor: accentColor,
                                            // 버튼 글자색
                                            foregroundColor: isDark ? const Color(0xFF121216) : Colors.white,
                                            elevation: 0,   // 그림자를 빼서 플랫하고 모던한 느낌
                                            padding: const EdgeInsets.symmetric(vertical: 14.0),
                                            // 입력창과 동일한 12.0 둥근 모서리
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.0),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.check_rounded,
                                            size: 19.0,
                                          ),
                                          // 버튼 텍스트 분기 ('Update' vs 'Save')
                                          label: Text(
                                            widget.existingSchedule != null ? l10n.update : l10n.save,
                                            style: const TextStyle(
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (widget.existingSchedule != null) ...[
                                        const SizedBox(width: 10.0),
                                        Tooltip(
                                          message: l10n.duplicateScheduleTooltip,
                                          child: InkWell(
                                            onTap: _isLoading ? null : () => _onDuplicatePressed(context),
                                            borderRadius: BorderRadius.circular(12.0),
                                            child: Container(
                                              height: 48.0,
                                              padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: isDark ? darkFieldFillColor : surfaceColor,
                                                borderRadius: BorderRadius.circular(12.0),
                                                border: Border.all(
                                                  color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.event_repeat_rounded,
                                                    color: accentColor,
                                                    size: 18.0,
                                                  ),
                                                  const SizedBox(width: 5.0),
                                                  Text(
                                                    l10n.duplicateSchedule,
                                                    style: TextStyle(
                                                      color: accentColor,
                                                      fontSize: 15.0,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            // 로딩 중일 때 전체 화면 터치 차단 및 중앙 프로그레스 바 표시
            if (_isLoading) LoadingOverlay(message: l10n.savingSchedules),
          ],
        ),
      ),
    );
  }

  void onSavePressed(BuildContext context) async {
    FocusScope.of(context).unfocus();   // 저장 버튼을 눌렀을 때 키보드부터 먼저 숨김
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();

    // debugPrint('startTime: $startTime');   // 시작 시간 출력
    // debugPrint('endTime: $endTime');   // 종료 시간 출력
    // debugPrint('content: $content');   // 내용 출력

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final l10n = AppLocalizations.of(context)!;
    
    // 종일 일정이 아닐 때만 시작 및 종료 시간 역전 검사
    if (!_isAllDay && endTime * 60 + endMinute <= startTime * 60 + startMinute) {
      AppSnackBar.showError(context, l10n.endTimeAfterStartError);
      return;
    }

    // 종일 일정이면 00:00 ~ 24:00으로 고정
    final finalStartTime = _isAllDay ? 0 : startTime;
    final finalEndTime = _isAllDay ? 24 : endTime;
    final finalStartMinute = _isAllDay ? 0 : startMinute;
    final finalEndMinute = _isAllDay ? 0 : endMinute;

    // 입력된 장소와 메모 정리 (비어 있으면 null 처리)
    final rawLocation = _locationController.text.trim();
    final rawMemo = _memoController.text.trim();
    final locationValue = rawLocation.isEmpty ? null : rawLocation;
    final memoValue = rawMemo.isEmpty ? null : rawMemo;

    // 로딩 시작 (터치 차단 및 프로그레스 바 표시)
    setState(() => _isLoading = true);
    try {
      final provider = context.read<ScheduleProvider>();

      // '단순 내용' 및 '시간 수정'과 '반복 주기 변경' 정확히 구분
      if (widget.existingSchedule != null) {
        final oldSchedule = widget.existingSchedule!;
        final isSameRepeatRule =
            _repeatType == oldSchedule.repeatType &&
            (_repeatType == RepeatType.none ||
                oldSchedule.repeatEndDate == null ||
                RepeatDateHelper.normalizeDate(oldSchedule.repeatEndDate!) ==
                    RepeatDateHelper.normalizeDate(_repeatEndDate));

        // 반복이 없으면 기존 일정 1개만 수정
        if (isSameRepeatRule) {
          final updatedModel = oldSchedule.copyWith(
            date: _selectedDate,
            startTime: finalStartTime,
            endTime: finalEndTime,
            startMinute: finalStartMinute,
            endMinute: finalEndMinute,
            content: content!,
            location: locationValue,
            memo: memoValue,
            colorHex: colorToHex(_selectedColor),
            reminderMinutes: _reminderMinutes,
            repeatType: _repeatType,
            repeatEndDate: _repeatType == RepeatType.none ? null : _repeatEndDate,
            isAllDay: _isAllDay,
            isDday: _isDday,
          );

          if (_repeatType != RepeatType.none &&
              provider.hasMatchingSchedules(oldSchedule)) {
            setState(() => _isLoading = false);
            final choice = await AppDialog.showThreeOptions<String>(
              context,
              title: l10n.updateScheduleTitle,
              content: l10n.updateRecurringContent,
              firstOptionText: l10n.updateThisOnly,
              firstOptionValue: 'Single',
              secondOptionText: l10n.updateAllRecurring,
              secondOptionValue: 'All',
              secondOptionColor: accentColor,
            );
            if (choice == null || !context.mounted) return;

            setState(() => _isLoading = true);
            if (choice == 'All') {
              await provider.updateMatchingSchedules(
                oldSchedule: oldSchedule,
                newTemplate: updatedModel,
              );
            } else {
              // '이 일정만 수정' 시 개별 단독 일정으로 분리
              await provider.updateSchedule(
                oldSchedule: oldSchedule,
                newSchedule: updatedModel.copyWith(
                  repeatType: RepeatType.none,
                  repeatEndDate: null,
                ),
              );
            }
          } else {
            await provider.updateSchedule(
              oldSchedule: oldSchedule,
              newSchedule: updatedModel,
            );
          }
        } else {
          // 반복 주기(또는 종료일) 자체가 변경된 경우 기존 반복 일정 정리 후 재생성
          if (provider.hasMatchingSchedules(oldSchedule)) {
            await provider.deleteMatchingSchedules(oldSchedule);
          } else {
            await provider.deleteSchedule(
              id: oldSchedule.id,
              date: oldSchedule.date,
            );
          }
          await provider.createRepeatedSchedules(
            baseSchedule: ScheduleModel(
              id: 'new_model',   // 임시 ID (어떤 값을 넣어도 서버에서 자동으로 생성된 값으로 대체)
              date: _selectedDate,
              startTime: finalStartTime,
              endTime: finalEndTime,
              startMinute: finalStartMinute,
              endMinute: finalEndMinute,
              content: content!,
              location: locationValue,
              memo: memoValue,
              colorHex: colorToHex(_selectedColor),
              reminderMinutes: _reminderMinutes,
              repeatType: _repeatType,
              repeatEndDate: _repeatEndDate,
              isAllDay: _isAllDay,
              isDday: _isDday,
            ),
            repeatType: _repeatType,
            endDate: _repeatEndDate,
          );
        }
      } else {
        // 새 일정 생성 (단일 또는 반복 일정)
        await provider.createRepeatedSchedules(
          baseSchedule: ScheduleModel(
            id: 'new_model',   // 임시 ID (어떤 값을 넣어도 서버에서 자동으로 생성된 값으로 대체)
            date: _selectedDate,
            startTime: finalStartTime,
            endTime: finalEndTime,
            startMinute: finalStartMinute,
            endMinute: finalEndMinute,
            content: content!,
            location: locationValue,
            memo: memoValue,
            colorHex: colorToHex(_selectedColor),
            reminderMinutes: _reminderMinutes,
            repeatType: _repeatType,
            repeatEndDate: _repeatEndDate,
            isAllDay: _isAllDay,
            isDday: _isDday,
          ),
          repeatType: _repeatType,
          endDate: _repeatEndDate,
        );
      }

      // 구글 반복 일정 인스턴스를 수정한 경우 안내 스낵바 표시
      if (widget.existingSchedule != null &&
          widget.existingSchedule!.id.startsWith('google_') &&
          RegExp(r'_\d{8}(T\d{6}Z)?$').hasMatch(widget.existingSchedule!.id) &&
          context.mounted) {
        AppSnackBar.showInfo(context, l10n.googleRecurringSingleUpdated);
      }

      // 비동기 작업 완료 후 위젯이 여전히 화면에 있을 때만 홈 화면으로 복귀
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } on Exception catch (e) {
      if (!context.mounted) return;
      final message = e.toString().contains('google_update_failed')
          ? l10n.googleEventUpdateFailed
          : l10n.authFailedWithCode('$e');
      AppSnackBar.showError(context, message);
    } finally {
      // 에러가 발생해 화면이 안 닫혔을 때도 로딩 상태를 안전하게 해제
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // 현재 일정을 다른 날짜로 복제하여 새 일정으로 생성
  Future<void> _onDuplicatePressed(BuildContext context) async {
    FocusScope.of(context).unfocus();   // 저장 버튼을 눌렀을 때 키보드부터 먼저 숨김
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();

    final l10n = AppLocalizations.of(context)!;
    // 종일 일정이 아닐 때만 시간 역전 검사
    if (!_isAllDay && endTime * 60 + endMinute <= startTime * 60 + startMinute) {
      AppSnackBar.showError(context, l10n.endTimeAfterStartError);
      return;
    }

    // 복제할 대상 날짜 선택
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
    if (picked == null || !context.mounted) return;

    // 현재 바텀 시트에 입력된 최신 값으로 원본 모델 조립
    final rawLocation = _locationController.text.trim();
    final rawMemo = _memoController.text.trim();
    final isGoogleEvent =
        widget.existingSchedule?.id.startsWith('google_') ?? false;
    // final locationValue = rawLocation.isEmpty ? null : rawLocation;
    // final memoValue = rawMemo.isEmpty ? null : rawMemo;

    final editedSource = ScheduleModel(
      id: isGoogleEvent ? 'google_new' : 'new_model',   // 임시 ID (어떤 값을 넣어도 서버에서 자동으로 생성된 값으로 대체)
      date: _selectedDate,
      startTime: startTime,
      endTime: endTime,
      startMinute: startMinute,
      endMinute: endMinute,
      repeatType: _repeatType,
      repeatEndDate: _repeatType == RepeatType.none ? null : _repeatEndDate,
      content: content!,
      location: rawLocation.isEmpty ? null : rawLocation,   // 비어 있으면 null 처리
      memo: rawMemo.isEmpty ? null : rawMemo,   // 비어 있으면 null 처리
      colorHex: colorToHex(_selectedColor),
      reminderMinutes: _reminderMinutes,
      isAllDay: widget.existingSchedule?.isAllDay ?? false,
      isDone: false,
    );

    // Provider 공통 복제 메서드 호출
    setState(() => _isLoading = true);   // 로딩 시작 (터치 차단 및 프로그레스 바 표시)
    try {
      await context.read<ScheduleProvider>().duplicateSchedule(
            source: editedSource,
            originalDate: _selectedDate,
            targetDate: picked,
          );

      if (!context.mounted) return;
      AppSnackBar.showSuccess(context, l10n.scheduleDuplicated);
      Navigator.of(context).pop();
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.showError(context, '$e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // 복사 및 외부 공유용 일정 텍스트 생성
  String _buildFormattedScheduleText() {
    formKey.currentState?.save();

    final dateStr =
        '${_selectedDate.year}.${_selectedDate.month.toString().padLeft(2, '0')}.${_selectedDate.day.toString().padLeft(2, '0')}';
    final startStr =
        '${startTime.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}';
    final endStr =
        '${endTime.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';

    final title = (content ?? '').trim();
    final location = _locationController.text.trim();
    final memo = _memoController.text.trim();

    final buffer = StringBuffer()
      ..writeln('📅 $dateStr ($startStr ~ $endStr)');
    if (title.isNotEmpty) {
      buffer.writeln('📌 $title');
    }
    if (location.isNotEmpty) {
      buffer.writeln('📍 $location');
    }
    if (memo.isNotEmpty) {
      buffer.write('📝 $memo');
    }

    return buffer.toString().trim();
  }

  // 일정 정보 외부 앱(카카오톡 및 메시지 등)으로 공유
  Future<void> _onShareSchedulePressed(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final text = _buildFormattedScheduleText();
    final title = (content ?? '').trim();

    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: title.isNotEmpty ? title : null,
      ),
    );
  }

  // 일정 정보 클립보드에 복사
  Future<void> _onCopySchedulePressed(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final text = _buildFormattedScheduleText();

    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    AppSnackBar.showSuccess(context, l10n.scheduleCopied);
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
      return AppLocalizations.of(context)!.enterContentError;
    }

    return null;
  }
}