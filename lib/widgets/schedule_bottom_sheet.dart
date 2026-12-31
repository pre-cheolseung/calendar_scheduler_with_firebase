import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/checklist_item.dart';
import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/utils/schedule_conflict_helper.dart';
import 'package:calendar_scheduler/utils/schedule_share_helper.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/color_tag_selector.dart';
import 'package:calendar_scheduler/widgets/custom_text_field.dart';
import 'package:calendar_scheduler/widgets/custom_time_picker.dart';
import 'package:calendar_scheduler/widgets/date_picker_card.dart';
import 'package:calendar_scheduler/widgets/loading_overlay.dart';
import 'package:calendar_scheduler/widgets/reminder_selector.dart';
import 'package:calendar_scheduler/widgets/repeat_selector.dart';
import 'package:calendar_scheduler/widgets/schedule_checklist_field.dart';
import 'package:calendar_scheduler/widgets/schedule_extra_fields.dart';
import 'package:calendar_scheduler/widgets/schedule_sheet_header.dart';
import 'package:calendar_scheduler/widgets/schedule_template_bar.dart';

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
  
  int startTime = 9;   // 시작 시간 저장 변수
  int endTime = 10;   // 종료 시간 저장 변수
  int startMinute = 0;   // 시작 분 저장 변수
  int endMinute = 0;   // 종료 시간 저장 변수
  String? content;   // 일정 내용 저장 변수
  List<ScheduleChecklistItem> _checklist = [];   // 체크리스트 내용 저장 변수
  int _templateApplyCount = 0;   // 템플릿이 적용될 때만 1씩 증가
  int? _reminderMinutes;   // 알림 상태 변수 (Default: null = 알림 없음)
  RepeatType _repeatType = RepeatType.none;   // 선택된 일정 반복 주기
  late DateTime _selectedDate;   // 선택된 일정 날짜 (수정 시 날짜 변경 가능)
  late DateTime _endDate;   // 일정 종료일 (Default: _selectedDate와 동일)
  late DateTime _repeatEndDate;   // 일정 반복 종료 날짜
  final ScrollController _scrollController = ScrollController();   // 스크롤
  final TextEditingController _locationController = TextEditingController();   // 장소 (선택 사항)
  final TextEditingController _memoController = TextEditingController();   // 상세 메모 (선택 사항)
  final TextEditingController _contentController = TextEditingController();   // 자주 쓰는 일정 템플릿
  bool _hasContent = false;   // 일정 내용 입력 여부 (저장 버튼 표시 조건)
  bool _isAllDay = false;   // 종일 일정 상태 변수
  bool _isDday = false;   // D-Day 배지 표시 상태 변수
  bool _isLoading = false;   // 저장 중 로딩 상태 변수
  bool _isSavedAndClosing = false;   // 저장 완료 후 닫히는 중에는 모든 경고 배너 숨김
  final FocusNode _contentFocusNode = FocusNode();   // FocusNode 관련 속성
  String? _inlineErrorMessage;   // 모달 시트 뒤로 가려지지 않는 인라인 에러 메시지 변수

  @override
  void initState() {
    super.initState();

    // 전달받은 날짜를 UTC 자정 기준으로 가장 먼저 초기화
    _selectedDate = DateTime.utc(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );

    // 새 일정을 등록할 경우 TextField autofocus 활성화
    if (widget.existingSchedule == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _contentFocusNode.requestFocus();
      });
    }

    // 수정 모드일 경우 전달받은 일정 종료일을 UTC 자정 기준으로 초기화
    if (widget.existingSchedule?.endDate != null) {
      final savedEnd = widget.existingSchedule!.endDate!;
      _endDate = DateTime.utc(savedEnd.year, savedEnd.month, savedEnd.day);
    } else {
      _endDate = _selectedDate;
    }

    // 수정 모드일 경우 기존 일정 값 복원
    if (widget.existingSchedule != null) {
      final existing = widget.existingSchedule!;
      _isAllDay = existing.isAllDay;
      startTime = existing.startTime;
      endTime = existing.endTime;
      startMinute = existing.startMinute;
      endMinute = existing.endMinute;
      _repeatType = existing.repeatType;
      content = existing.content;
      _hasContent = existing.content.trim().isNotEmpty;   // 수정 모드 진입 시 버튼 표시
      _checklist = List.of(existing.checklist);
      // 수정 모드일 경우 기존 장소 및 메모를 불러오고, 새 일정이면 빈 칸('')으로 시작
      _locationController.text = existing.location ?? '';
      _memoController.text = existing.memo ?? '';
      _contentController.text = existing.content;
      _reminderMinutes = existing.reminderMinutes;   // 기존 알림 값 복원
      _isDday = existing.isDday;
      // 기존 일정 색상 태그 복원
      if (existing.colorHex != null) {
        _selectedColor = hexToColor(existing.colorHex);
      }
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
  }

  // 기본 알림 시간 설정
  Future<void> _loadDefaultReminder() async {
    final defaultMinutes =
        await NotificationService.instance.getDefaultReminderMinutes();
    if (!mounted || defaultMinutes == null) return;
    setState(() => _reminderMinutes = defaultMinutes);
  }

  // 메모리 누수 방지
  @override
  void dispose() {
    _locationController.dispose();
    _memoController.dispose();
    _contentController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  // 시작 시간 및 분을 바꾸기 직전의 일정 길이(분)를 유지한 채 자동으로 +1시간 보정하며 종료 시간 및 종료일을 함께 이동
  void _shiftEndTimeWithDuration(int prevDurationMinutes) {
    final safeDuration = prevDurationMinutes > 0 ? prevDurationMinutes : 60;
    final startTotalMinutes = startTime * 60 + startMinute;
    final newEndTotalMinutes = startTotalMinutes + safeDuration;

    // 종료 시각이 시작 시각보다 이르거나 같으면 +1시간 보정
    final extraDays = newEndTotalMinutes ~/ (24 * 60);
    final remainderMinutes = newEndTotalMinutes % (24 * 60);

    // 딱 자정(24:00)으로 떨어지는 경우: 당일 24:00으로 표시
    if (extraDays == 1 && remainderMinutes == 0) {
      _endDate = _selectedDate;
      endTime = 24;
      endMinute = 0;
    // 23:15 ~ 23:45 시작이면 자동으로 다음 날 00:15 ~ 00:45로 보정
    } else {
      _endDate = DateTime.utc(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day + extraDays,
      );
      endTime = remainderMinutes ~/ 60;
      endMinute = remainderMinutes % 60;
    }
  }

  // 현재 설정된 총 일정 길이(분) 계산 헬퍼
  int _currentDurationMinutes() {
    final dayDiff = _endDate.difference(_selectedDate).inDays;
    final startTotal = startTime * 60 + startMinute;
    final endTotal = dayDiff * 24 * 60 + endTime * 60 + endMinute;
    return endTotal - startTotal;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final activeTagColor = hexToColor(colorToHex(_selectedColor), isDark: isDark);
    final warningColor = isDark ? darkScheduleTagColors[4] : scheduleTagColors[4];
    final warningTextColor = isDark ? darkScheduleTagColors[4] : const Color(0xFFB45309);
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;   // 키보드 높이
    // 구글 캘린더에서 불러온 일정은 현재 앱의 5가지 색상 태그나 반복 저장 구조가 없기 때문에,
    // 구글 일정을 수정할 때는 두 위젯만 화면에서 숨기고 제목·날짜·시간·장소·메모·알림만 수정
    final isGoogleEvent = widget.existingSchedule?.id.startsWith('google_') ?? false;
    final overlappingSchedules = (_isAllDay || _isLoading || _isSavedAndClosing)
        ? <ScheduleModel>[]
        : ScheduleConflictHelper.findOverlappingSchedules(
            cache: context.read<ScheduleProvider>().cache,
            startDate: _selectedDate,
            endDate: _endDate,
            startTime: startTime,
            startMinute: startMinute,
            endTime: endTime,
            endMinute: endMinute,
            excludeId: widget.existingSchedule?.id,
          );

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
                  onTap: () => FocusScope.of(context).unfocus(),   // 터치하면 키보드와 커서 숨김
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
                          // 드래그 핸들 바 + 우측 [복사] + [공유] + [닫기] 버튼
                          ScheduleSheetHeader(
                          showDoneButton: bottomInset > 0,   // 좌측: 키보드가 올라왔을 때만 [완료] 버튼 표시
                          isLoading: _isLoading,
                          onCopyPressed: () {
                            FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
                            formKey.currentState?.save();
                            ScheduleShareHelper.copyToClipboard(
                              context,
                              date: _selectedDate,
                              startTime: startTime,
                              startMinute: startMinute,
                              endTime: endTime,
                              endMinute: endMinute,
                              isAllDay: _isAllDay,
                              allDayLabel: l10n.allDayLabel,
                              title: content ?? '',
                              location: _locationController.text,
                              memo: _memoController.text,
                            );
                          },
                          onSharePressed: () {
                            FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
                            formKey.currentState?.save();
                            ScheduleShareHelper.share(
                              date: _selectedDate,
                              startTime: startTime,
                              startMinute: startMinute,
                              endTime: endTime,
                              endMinute: endMinute,
                              isAllDay: _isAllDay,
                              allDayLabel: l10n.allDayLabel,
                              title: content ?? '',
                              location: _locationController.text,
                              memo: _memoController.text,
                            );
                          },
                          onClosePressed: () => Navigator.of(context).pop(),
                        ),
                        // 모달 시트 위에 선명하게 보이는 인라인 에러 배너
                        if (_inlineErrorMessage != null && !_isSavedAndClosing) ...[
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10.0),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 9.0,
                            ),
                            decoration: BoxDecoration(
                              color: errorColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(
                                color: errorColor.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  color: errorColor,
                                  size: 18.0,
                                ),
                                const SizedBox(width: 8.0),
                                Expanded(
                                  child: Text(
                                    _inlineErrorMessage!,
                                    style: TextStyle(
                                      color: errorColor,
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        // 입력 항목 영역만 Flexible + SingleChildScrollView
                        Flexible(
                          child: SingleChildScrollView(
                            // 맨 위에서 아래로 당길 때 바텀 시트 닫힘 전달
                            physics: const ClampingScrollPhysics(),
                            controller: _scrollController,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 일정 내용 입력창
                                CustomTextField(
                                  key: ValueKey('content_$_templateApplyCount'),   // 새 일정일 때만 자동 포커스
                                  focusNode: _contentFocusNode,   // FocusNode 관련 속성
                                  label: l10n.contentLabel,
                                  isTime: false,
                                  // 기존 내용을 미리 입력
                                  initialValue: content,
                                  onChanged: (String val) {
                                    final hasText = val.trim().isNotEmpty;
                                    // 값이 바뀔 때마다 매번 setState하지 않고, 상태가 달라질 때만 리빌드
                                    if (_hasContent != hasText) {
                                      setState(() => _hasContent = hasText);
                                    }
                                  },
                                  // 저장이 실행되면 content 변수에 텍스트 필드 값 저장
                                  onSaved: (String? val) => content = val,
                                  validator: contentValidator,   // 검증 함수
                                ),
                                // 자주 쓰는 일정 템플릿 및 종일 일정 스위치 카드 (구글 일정 제외)
                                if (!isGoogleEvent) ...[
                                  const SizedBox(height: 10.0),
                                  // 자주 쓰는 일정 템플릿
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
                                        _contentFocusNode.unfocus();   // content Focus 해제
                                        _inlineErrorMessage = null;
                                        _isAllDay = false;   // 템플릿 적용 시 시간 일정으로 전환
                                        content = template.content;
                                        // 템플릿 적용 시 버튼 표시
                                        _hasContent = template.content.trim().isNotEmpty;
                                        _templateApplyCount++;   // 템플릿을 눌렀을 때만 키 값을 변경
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
                                  const SizedBox(height: 10.0),
                                  // 종일 일정 스위치 카드
                                  ScheduleSwitchTile(
                                    icon: Icons.wb_sunny_outlined,
                                    iconColor: _selectedColor,
                                    title: l10n.allDayToggle,
                                    value: _isAllDay,
                                    activeTrackColor: activeTagColor,
                                    onChanged: (val) {
                                      setState(() {
                                        _contentFocusNode.unfocus();   // content Focus 해제
                                        _inlineErrorMessage = null;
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
                                ],
                                const SizedBox(height: 10.0),
                                Row(
                                  children: [
                                    // 일정 시작일
                                    Expanded(
                                      child: DatePickerCard(
                                        label: l10n.startDateLabel,
                                        compact: true,
                                        selectedDate: _selectedDate,
                                        onDateChanged: (newDate) {
                                          setState(() {
                                            _contentFocusNode.unfocus();   // content Focus 해제
                                            _inlineErrorMessage = null;
                                            final prevDiff = _endDate.difference(_selectedDate).inDays;
                                            _selectedDate = newDate;
                                            _endDate = DateTime.utc(
                                              newDate.year,
                                              newDate.month,
                                              newDate.day + (prevDiff > 0 ? prevDiff : 0),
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
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12.0),
                                    // 일정 종료일
                                    Expanded(
                                      child: DatePickerCard(
                                        label: l10n.endDateLabel,
                                        compact: true,
                                        selectedDate: _endDate,
                                        firstDate: _selectedDate,
                                        onDateChanged: (newEndDate) {
                                          setState(() {
                                            _contentFocusNode.unfocus();   // content Focus 해제
                                            _inlineErrorMessage = null;
                                            _endDate = newEndDate;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                // 시간 겹침 자동 감지 안내 박스 (겹치는 일정이 있을 때만 표시)
                                if (overlappingSchedules.isNotEmpty) ...[
                                  const SizedBox(height: 8.0),
                                  Builder(
                                    builder: (context) {
                                      return Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12.0,
                                          vertical: 8.0,
                                        ),
                                        decoration: BoxDecoration(
                                          color: warningColor.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(10.0),
                                          border: Border.all(
                                            color: warningColor.withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.warning_amber_rounded,
                                              color: warningTextColor,
                                              size: 18.0,
                                            ),
                                            const SizedBox(width: 8.0),
                                            Expanded(
                                              child: Text(
                                                _buildConflictMessage(
                                                  l10n,
                                                  overlappingSchedules,
                                                ),
                                                style: TextStyle(
                                                  color: warningTextColor,
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                                // 종일 일정이 아닐 때만 시작 시간 및 종료 시간 선택 표시
                                if (!_isAllDay) ...[
                                  const SizedBox(height: 10.0),
                                  // 시작 시간 및 종료 시간 선택
                                  Row(
                                    children: [
                                      // 시작 시간
                                      Expanded(
                                        child: CustomTimePicker(
                                          label: l10n.startTimeLabel,
                                          selectedHour: startTime,
                                          selectedMinute: startMinute,
                                          maxHour: 23,   // 시작 시간은 00시 ~ 23시까지만 표시
                                          onChanged: (pickedHour) {
                                            setState(() {
                                              _contentFocusNode.unfocus();   // content Focus 해제
                                              _inlineErrorMessage = null;
                                              final prevDuration = _currentDurationMinutes();
                                              startTime = pickedHour;
                                              _shiftEndTimeWithDuration(prevDuration);
                                            });
                                          },
                                          onMinuteChanged: (pickedMinute) {
                                            setState(() {
                                              _contentFocusNode.unfocus();   // content Focus 해제
                                              _inlineErrorMessage = null;
                                              final prevDuration = _currentDurationMinutes();
                                              startMinute = pickedMinute;
                                              _shiftEndTimeWithDuration(prevDuration);
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 16.0),
                                      // 종료 시간
                                      Expanded(
                                        child: CustomTimePicker(
                                          label: l10n.endTimeLabel,
                                          selectedHour: endTime,
                                          selectedMinute: endMinute,
                                          onChanged: (pickedHour) {
                                            setState(() {
                                              _contentFocusNode.unfocus();   // content Focus 해제
                                              _inlineErrorMessage = null;
                                              endTime = pickedHour;
                                              if (endTime == 24) endMinute = 0;
                                            });
                                          },
                                          onMinuteChanged: (pickedMinute) {
                                            setState(() {
                                              _contentFocusNode.unfocus();   // content Focus 해제
                                              _inlineErrorMessage = null;
                                              endMinute = endTime == 24 ? 0 : pickedMinute;
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 10.0),
                                // 구글 캘린더에서 불러온 일정은 현재 앱의 반복 저장 구조가 없음 (구글 일정 제외)
                                if (!isGoogleEvent) ...[
                                  // 일정 반복 주기 선택
                                  RepeatSelector(
                                    selectedDate: _selectedDate,
                                    repeatType: _repeatType,
                                    repeatEndDate: _repeatEndDate,
                                    onRepeatTypeChanged: (type) {
                                      FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
                                      setState(() => _repeatType = type);
                                    },
                                    onEndDateChanged: (date) {
                                      setState(() {
                                        _contentFocusNode.unfocus();   // content Focus 해제
                                        _repeatEndDate = date;
                                      });
                                    },
                                  ),
                                ],
                                const SizedBox(height: 10.0),
                                // 색상 태그
                                if (!isGoogleEvent) ...[
                                  ColorTagSelector(
                                    selectedColor: _selectedColor,
                                    onColorSelected: (color) {
                                      FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
                                      setState(() => _selectedColor = color);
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
                                // 체크리스트 선택 입력 위젯
                                if (!isGoogleEvent) ...[
                                  const SizedBox(height: 10.0),
                                  ScheduleChecklistField(
                                    items: _checklist,
                                    onChanged: (updated) => setState(() => _checklist = updated),
                                  ),
                                ],
                                const SizedBox(height: 10.0),
                                // 장소 및 메모 선택 입력 위젯
                                ScheduleExtraFields(
                                  locationController: _locationController,
                                  memoController: _memoController,
                                ),
                                const SizedBox(height: 10.0),
                                // D-Day 토글 스위치 카드
                                ScheduleSwitchTile(
                                  icon: Icons.flag_outlined,
                                  iconColor: _selectedColor,
                                  title: l10n.ddayLabel,
                                  subtitle: l10n.ddaySubtitle,
                                  value: _isDday,
                                  activeTrackColor: activeTagColor,
                                  onChanged: (val) => setState(() => _isDday = val),
                                ),
                                const SizedBox(height: 8.0),   // 스크롤 끝과 하단 고정 버튼 사이 여백
                              ],
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.25),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              );
                            },
                            child: _hasContent
                                ? Column(
                                    key: const ValueKey('save_button_area'),
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // 키보드가 올라오면 bottomInset만큼 위로 같이 뜨고, 닫히면 최하단에 고정
                                      Divider(
                                        color: isDark ? const Color(0xFF2E2E38) : Colors.grey.shade200,
                                        height: 1,
                                      ),
                                      const SizedBox(height: 10.0),
                                      // 새 일정: [저장] 버튼
                                      // 수정 모드: 넓은 [수정] 버튼 + 정사각형 [복제] 버튼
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
                                                foregroundColor: isDark
                                                    ? const Color(0xFF121216)
                                                    : Colors.white,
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
                                  )
                                : const SizedBox.shrink(key: ValueKey('empty_button_area')),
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
    if (!formKey.currentState!.validate()) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      }
      return;
    }
    formKey.currentState!.save();

    // debugPrint('startTime: $startTime');   // 시작 시간 출력
    // debugPrint('endTime: $endTime');   // 종료 시간 출력
    // debugPrint('content: $content');   // 내용 출력

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final l10n = AppLocalizations.of(context)!;
    final isSameDay = _endDate == _selectedDate;
    // 같은 날이고 종일 일정이 아닐 때만 시작 및 종료 시간 역전 검사 (인라인 에러 배너로 표시)
    if (!_isAllDay && isSameDay && endTime * 60 + endMinute <= startTime * 60 + startMinute) {
      setState(() => _inlineErrorMessage = l10n.endTimeAfterStartError);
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
    setState(() {
      _inlineErrorMessage = null;
      _isLoading = true;
    });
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
            endDate: _endDate.isAfter(_selectedDate) ? _endDate : null,
            startTime: finalStartTime,
            endTime: finalEndTime,
            startMinute: finalStartMinute,
            endMinute: finalEndMinute,
            content: content!,
            checklist: _checklist,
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
              endDate: _endDate.isAfter(_selectedDate) ? _endDate : null,
              startTime: finalStartTime,
              endTime: finalEndTime,
              startMinute: finalStartMinute,
              endMinute: finalEndMinute,
              content: content!,
              checklist: _checklist,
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
            endDate: _endDate.isAfter(_selectedDate) ? _endDate : null,
            startTime: finalStartTime,
            endTime: finalEndTime,
            startMinute: finalStartMinute,
            endMinute: finalEndMinute,
            content: content!,
            checklist: _checklist,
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
        _isSavedAndClosing = true;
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
      if (mounted && !_isSavedAndClosing) {
        setState(() => _isLoading = false);
      }
    }
  }

  // 현재 일정을 다른 날짜로 복제하여 새 일정으로 생성
  Future<void> _onDuplicatePressed(BuildContext context) async {
    FocusScope.of(context).unfocus();   // 저장 버튼을 눌렀을 때 키보드부터 먼저 숨김
    if (!formKey.currentState!.validate()) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      }
      return;
    }
    formKey.currentState!.save();

    final l10n = AppLocalizations.of(context)!;
    final isSameDay = _endDate == _selectedDate;
    // 같은 날이고 종일 일정이 아닐 때만 시작 및 종료 시간 역전 검사 (인라인 에러 배너로 표시)
    if (!_isAllDay && isSameDay && endTime * 60 + endMinute <= startTime * 60 + startMinute) {
      setState(() => _inlineErrorMessage = l10n.endTimeAfterStartError);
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

    final editedSource = ScheduleModel(
      id: isGoogleEvent ? 'google_new' : 'new_model',   // 임시 ID (어떤 값을 넣어도 서버에서 자동으로 생성된 값으로 대체)
      date: _selectedDate,
      endDate: _endDate.isAfter(_selectedDate) ? _endDate : null,
      startTime: startTime,
      endTime: endTime,
      startMinute: startMinute,
      endMinute: endMinute,
      repeatType: _repeatType,
      repeatEndDate: _repeatType == RepeatType.none ? null : _repeatEndDate,
      content: content!,
      checklist: _checklist,
      location: rawLocation.isEmpty ? null : rawLocation,   // 비어 있으면 null 처리
      memo: rawMemo.isEmpty ? null : rawMemo,   // 비어 있으면 null 처리
      colorHex: colorToHex(_selectedColor),
      reminderMinutes: _reminderMinutes,
      isAllDay: _isAllDay,
      isDone: false,
      isDday: _isDday,
    );

    // Provider 공통 복제 메서드 호출
    // 로딩 시작 (터치 차단 및 프로그레스 바 표시)
    setState(() {
      _inlineErrorMessage = null;
      _isLoading = true;
    });
    try {
      await context.read<ScheduleProvider>().duplicateSchedule(
            source: editedSource,
            originalDate: _selectedDate,
            targetDate: picked,
          );

      if (!context.mounted) return;
      AppSnackBar.showSuccess(context, l10n.scheduleDuplicated);
      _isSavedAndClosing = true;
      Navigator.of(context).pop();
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.showError(context, '$e');
    } finally {
      if (mounted && !_isSavedAndClosing) {
        setState(() => _isLoading = false);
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
      return AppLocalizations.of(context)!.enterContentError;
    }
    return null;
  }

  // 시간 겹침 자동 감지 배너 문구
  String _buildConflictMessage(AppLocalizations l10n, List<ScheduleModel> conflicts) {
    final first = conflicts.first;
    final startStr =
        '${first.startTime.toString().padLeft(2, '0')}:${first.startMinute.toString().padLeft(2, '0')}';
    final endStr =
        '${first.endTime.toString().padLeft(2, '0')}:${first.endMinute.toString().padLeft(2, '0')}';

    if (conflicts.length == 1) {
      return l10n.scheduleConflictSingle('$startStr~$endStr', first.content);
    }
    return l10n.scheduleConflictMultiple(first.content, conflicts.length - 1);
  }
}