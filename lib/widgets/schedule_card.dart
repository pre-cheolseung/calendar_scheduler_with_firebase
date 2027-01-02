import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/services/map_service.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';

import 'package:url_launcher/url_launcher.dart';

// 일정 위젯
class ScheduleCard extends StatelessWidget {
  final DateTime? displayDate;   // 현재 달력에서 선택된 기준 날짜
  final DateTime? startDate;   // 일정 시작일
  final DateTime? endDate;   // 일정 종료일 (null이거나 startDate와 같으면 당일 일정)
  final int startTime;
  final int endTime;
  final int startMinute;
  final int endMinute;
  final String content;
  final int checklistTotal;
  final int checklistDone;
  final String? location;   // 장소 필드
  final String? memo;   // 메모 필드
  final Color tagColor;   // 일정 색상 태그
  final bool isGoogleEvent;   // 구글 일정 여부
  final bool hasReminder;   // 알림 설정 여부
  final bool isAllDay;   // 종일 일정 여부
  final bool isDone;   // 일정 완료 여부
  final String? ddayText;   // null이 아닐 때만 D-Day 배지 표시 ('D-Day', 'D-3', 'D+2')
  final VoidCallback? onToggleDone;   // 완료 체크박스 탭 콜백
  final VoidCallback? onPostponeTomorrow;   // 내일로 미루기 탭 콜백

  const ScheduleCard({
    super.key,
    this.displayDate,
    this.startDate,
    this.endDate,
    required this.startTime,
    required this.endTime,
    required this.startMinute,
    required this.endMinute,
    required this.content,
    this.checklistTotal = 0,
    this.checklistDone = 0,
    this.location,
    this.memo,
    this.tagColor = primaryColor,   // Default: 기본 색상
    this.isGoogleEvent = false,
    this.hasReminder = false,   // Default: false
    this.isAllDay = false,
    this.isDone = false,
    this.ddayText,
    this.onToggleDone,
    this.onPostponeTomorrow,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isDone ? 0.55 : 1.0,   // 완료된 일정은 은은하게 흐림 처리
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,   // 라이트 및 다크 모드 카드 배경색 자동 적용
          border: Border.all(
            color: tagColor.withValues(alpha: isDone ? 0.25 : 0.4),
            width: 1.0,
          ),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          // 높이를 내부 위젯들의 최대 높이로 설정
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 카드 왼쪽 색상 태그 바 (세로 전체 높이 채움)
                Container(
                  width: 4.0,
                  constraints: const BoxConstraints(minHeight: 38.0),
                  decoration: BoxDecoration(
                    color: tagColor,
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ),
                const SizedBox(width: 12.0),
                // 시작과 종료 시간을 보여주는 위젯
                _Time(
                  displayDate: displayDate,
                  startDate: startDate,
                  endDate: endDate,
                  startTime: startTime,
                  endTime: endTime,
                  startMinute: startMinute,
                  endMinute: endMinute,
                  color: tagColor,
                  isAllDay: isAllDay,
                  isDone: isDone,
                ),
                const SizedBox(width: 16.0),
                // 일정 내용, 메타 배지(D-Day·알림), 장소, 메모를 보여주는 위젯
                _Content(
                  startDate: startDate,
                  endDate: endDate,
                  content: content,
                  checklistTotal: checklistTotal,
                  checklistDone: checklistDone,
                  location: location,
                  memo: memo,
                  color: tagColor,
                  isGoogleEvent: isGoogleEvent,
                  hasReminder: hasReminder,
                  isDone: isDone,
                  ddayText: ddayText,
                ),
                // 우측 액션 버튼 그룹
                if ((!isDone && onPostponeTomorrow != null) ||
                    onToggleDone != null) ...[
                  const SizedBox(width: 8.0),
                  // 시간 높이에 맞춰 상단 정렬
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 우측 내일로 미루기 버튼 (미완료 일정일 때만 표시)
                          if (!isDone && onPostponeTomorrow != null)
                            Tooltip(
                              message: AppLocalizations.of(context)!.postponeToTomorrowTooltip,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPostponeTomorrow,
                                child: Padding(
                                  padding: const EdgeInsets.all(2.0),
                                  child: Container(
                                    height: 22.0,
                                    width: 22.0,
                                    decoration: BoxDecoration(
                                      color: tagColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6.0),
                                    ),
                                    child: Icon(
                                      Icons.keyboard_double_arrow_right_rounded,
                                      color: tagColor,
                                      size: 16.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (!isDone &&
                              onPostponeTomorrow != null &&
                              onToggleDone != null)
                            const SizedBox(width: 8.0),
                          // 우측 완료 체크박스 버튼
                          if (onToggleDone != null)
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onToggleDone,
                              child: Padding(
                                padding: const EdgeInsets.all(2.0),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  height: 22.0,
                                  width: 22.0,
                                  decoration: BoxDecoration(
                                    color: isDone ? tagColor : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6.0),
                                    border: Border.all(
                                      color: isDone
                                          ? tagColor
                                          : tagColor.withValues(alpha: 0.65),
                                      width: 1.8,
                                    ),
                                  ),
                                  child: isDone
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 15.0,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 시작과 종료 시간을 보여주는 위젯
class _Time extends StatelessWidget {
  final DateTime? displayDate;   // 현재 달력에서 선택된 기준 날짜
  final DateTime? startDate;   // 일정 시작일
  final DateTime? endDate;   // 일정 종료일 (null이거나 startDate와 같으면 당일 일정)
  final int startTime;   // 시작 시간
  final int endTime;   // 종료 시간
  final int startMinute;   // 종료 분
  final int endMinute;   // 종료 분
  final Color color;   // 시간 글자 색
  final bool isAllDay;   // 종일 일정 여부
  final bool isDone;   // 일정 완료 여부

  const _Time({
    this.displayDate,
    this.startDate,
    this.endDate,
    required this.startTime,
    required this.endTime,
    required this.startMinute,
    required this.endMinute,
    required this.color,
    this.isAllDay = false,
    this.isDone = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textStyle = TextStyle(
      color: color,   // 전달받은 tagColor 사용
      fontFeatures: const [FontFeature.tabularFigures()],   // iOS에서 '0' 등 숫자 폭 균일화
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      decoration: isDone ? TextDecoration.lineThrough : null,
      decorationColor: color,
    );

    // 날짜 관계 계산 (종일 일정 및 연속 일정 중간일 판별용)
    bool isMiddleDay = false;
    int dayDiff = 0;
    DateTime? sDay;

    if (displayDate != null && startDate != null && endDate != null) {
      final current = DateTime.utc(displayDate!.year, displayDate!.month, displayDate!.day);
      sDay = DateTime.utc(startDate!.year, startDate!.month, startDate!.day);
      final eDay = DateTime.utc(endDate!.year, endDate!.month, endDate!.day);
      dayDiff = eDay.difference(sDay).inDays;

      if (dayDiff > 0 && current != sDay && current != eDay) {
        isMiddleDay = true;
      }
    }

    // 종일 일정이거나 2박 3일 이상의 중간 날짜인 경우 한 줄 중앙 배치
    if (isAllDay || isMiddleDay) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 54.0),   // 일반 시간과 시작선 정렬 유지 + 글자 잘림 방지
        child: Center(
          child: Text(
            isAllDay ? l10n.allDayLabel : l10n.multiDayOngoingLabel,
            maxLines: 1,
            softWrap: false,
            style: textStyle.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    // 숫자가 두 자릿수가 안 되면 0을 삽입
    final startStr =
        '${startTime.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}';
    final endStr =
        '${endTime.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';

    String topText = startStr;
    String bottomText = '~ $endStr';
    double topFontSize = 16.0;

    // 연속 일정
    if (dayDiff > 0 && sDay != null) {
      final current = DateTime.utc(displayDate!.year, displayDate!.month, displayDate!.day);
      if (current == sDay) {
        // 시작일: 23:00 / +1일
        bottomText = l10n.multiDayNextDayTime(dayDiff);
      } else {
        // 종료일: 전일 / ~ 02:00
        topText = dayDiff == 1
            ? l10n.multiDayPrevDayTime
            : '${sDay.month}/${sDay.day}';
        topFontSize = 13.5;
      }
    }

    // 시간을 위에서 아래로 배치 (고정 width 대신 minWidth를 주어 iOS에서도 잘리지 않음)
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 54.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,   // 카드 세로 중앙 정렬
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 첫 줄 높이를 20px로 고정해 폰트 크기(16.0 vs 13.5)가 달라도 둘째 줄 시작선 일치
          SizedBox(
            height: 20.0,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                topText,
                maxLines: 1,
                softWrap: false,
                style: textStyle.copyWith(
                  fontSize: topFontSize,
                  height: 1.15,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            bottomText,
            maxLines: 1,
            softWrap: false,
            style: textStyle.copyWith(
              fontSize: 10.5,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

// 일정 내용, 상태 배지(D-Day·알림), 장소, 메모를 깔끔하게 분리해 보여주는 위젯
class _Content extends StatelessWidget {
  final DateTime? startDate;   // 일정 시작일
  final DateTime? endDate;   // 일정 종료일 (null이거나 startDate와 같으면 당일 일정)
  final String content;   // 내용
  final int checklistTotal;   // 전체 체크리스트
  final int checklistDone;   // 완료 체크리스트
  final String? location;   // 장소 (선택)
  final String? memo;   // 메모 (선택)
  final Color color;   // 알림 여부 색
  final bool isGoogleEvent;   // 구글 일정 여부
  final bool hasReminder;   // 알림 설정 여부
  final bool isDone;   // 일정 완료 여부
  final String? ddayText;   // D-Day 배지

  const _Content({
    this.startDate,
    this.endDate,
    required this.content,
    this.checklistTotal = 0,
    this.checklistDone = 0,
    this.location,
    this.memo,
    this.color = primaryColor,
    this.isGoogleEvent = false,
    this.hasReminder = false,
    this.isDone = false,
    this.ddayText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? darkSubTextColor : subTextColor;
    final decoration = isDone ? TextDecoration.lineThrough : null;
    final hasLocation = location != null && location!.isNotEmpty;
    final hasMemo = memo != null && memo!.isNotEmpty;
    final isMultiDay = startDate != null && endDate != null &&
        DateTime.utc(endDate!.year, endDate!.month, endDate!.day)
        .isAfter(DateTime.utc(startDate!.year, startDate!.month, startDate!.day));
    final hasMetaRow = isMultiDay || checklistTotal > 0 || ddayText != null || hasReminder || hasLocation;
    
    // 최대한 넓게 확장
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,   // 세로 중앙 정렬
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1번째 줄: 구글 아이콘 + 순수 일정 제목
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isGoogleEvent) ...[   // 조건이 참일 때만 실행하는 스프레드 연산자
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  // Google 컬러 포인트 'G' 배지
                  child: Image.asset(
                    'assets/img/google_logo.png',
                    height: 15.0,
                    width: 15.0,
                  ),
                ),
                const SizedBox(width: 6.0),
              ],
              Expanded(
                child: Text(
                  content,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,   // 라이트 -> 검정, 다크 -> 흰색 자동 전환
                    decoration: decoration,
                    decorationColor: mutedColor,
                    fontSize: 15.0,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          // 2번째 줄: [D-Day 배지] · [🔔 알림] · [📍 장소] 한 줄 통합
          if (hasMetaRow) ...[   // 조건이 참일 때만 실행하는 스프레드 연산자
            const SizedBox(height: 6.0),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // 기간 배지 표시
                if (isMultiDay)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6.0,
                      vertical: 2.0,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    child: Text(
                      '${startDate!.month}/${startDate!.day} ~ ${endDate!.month}/${endDate!.day}',
                      style: TextStyle(
                        color: color,   // 전달받은 tagColor 사용
                        fontSize: 11.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                // 체크리스트 배지 표시
                if (checklistTotal > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.checklist_rounded,
                        color: color,   // 전달받은 tagColor 사용
                        size: 13.5,
                      ),
                      const SizedBox(width: 2.0),
                      Text(
                        '$checklistDone/$checklistTotal',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                // D-Day 배지 표시 (isDday == true인 일정만 표시)
                if (ddayText != null)
                  DdayBadge(
                    color: color,   // 전달받은 tagColor 사용
                    text: ddayText!,
                  ),
                // 알림이 켜져 있을 때만 내용 오른쪽 끝에 종 아이콘 표시
                if (hasReminder)
                  Icon(
                    Icons.notifications_active_rounded,
                    color: color,   // 전달받은 tagColor 사용
                    size: 14.0,
                  ),
                // 장소가 있을 때만 핀 아이콘 + 한 줄 요약 표시 + 탭하면 지도 앱으로 연결
                if (hasLocation)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _openMapForLocation(context, location!.trim()),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: color,   // 전달받은 tagColor 사용
                            size: 13.0,
                          ),
                          const SizedBox(width: 2.0),
                          Flexible(
                            child: Text(
                              location!.trim(),
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 12.0,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.underline,
                                decorationColor: mutedColor.withValues(alpha: 0.6),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          // 3번째 줄: 메모 요약 (있을 때만 표시)
          if (hasMemo) ...[   // 조건이 참일 때만 실행하는 스프레드 연산자
            const SizedBox(height: 4.0),
            Row(
              children: [
                Icon(
                  Icons.notes_rounded,
                  color: color,   // 전달받은 tagColor 사용
                  size: 13.0,
                ),
                const SizedBox(width: 4.0),
                Expanded(
                  child: Text(
                    memo!.trim(),
                    style: TextStyle(
                      color: mutedColor.withValues(alpha: 0.85),
                      fontSize: 12.0,
                      decoration: decoration,
                      decorationColor: mutedColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // 지도 앱 설정
  Future<void> _openMapForLocation(BuildContext context, String query) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final l10n = AppLocalizations.of(context)!;

    // 저장된 기본 지도 앱 조회
    PreferredMapApp? targetMap = await MapService.instance.getPreferredMap();
    if (!context.mounted) return;

    // 미설정 상태일 때만 다이얼로그 표시
    if (targetMap == null) {
      bool rememberChoice = true;   // 기본 체크 상태 (원치 않으면 false로 변경)

      final result = await showDialog<({PreferredMapApp app, bool remember})>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => SimpleDialog(
            backgroundColor: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            title: Text(
              l10n.selectMapTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.92)
                    : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 17.0,
              ),
            ),
            children: [
              // 지도 앱 목록
              ...PreferredMapApp.values.map((app) {
                return SimpleDialogOption(
                  onPressed: () => Navigator.of(ctx).pop(
                    (app: app, remember: rememberChoice),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 10.0,
                        width: 10.0,
                        decoration: BoxDecoration(
                          color: MapService.instance.getBrandColor(app),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Text(
                        MapService.instance.getDisplayName(l10n, app),
                        style: TextStyle(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.9)
                              : Colors.black87,
                          fontSize: 15.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(height: 16.0, indent: 16.0, endIndent: 16.0),
              // '다음부터 이 지도로 계속 열기' 체크박스 행
              InkWell(
                onTap: () => setDialogState(() {
                  rememberChoice = !rememberChoice;
                }),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 6.0,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24.0,
                        height: 24.0,
                        child: Checkbox(
                          value: rememberChoice,
                          activeColor: accentColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                          onChanged: (val) => setDialogState(() {
                            rememberChoice = val ?? false;
                          }),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Text(
                          l10n.alwaysUseSelectedMap,
                          style: TextStyle(
                            color: isDark ? darkSubTextColor : subTextColor,
                            fontSize: 13.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      // 다이얼로그 바깥 터치로 취소한 경우 종료
      if (result == null || !context.mounted) return;

      targetMap = result.app;

      // 체크박스가 선택된 경우에만 기본 지도로 저장
      if (result.remember) {
        await MapService.instance.setPreferredMap(targetMap);
      }
    }

    // 선택된 지도로 이동
    final targetUri = MapService.instance.buildMapUri(targetMap, query);
    final launched = await launchUrl(
      targetUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      AppSnackBar.showError(context, l10n.openMapFailed);
    }
  }
}

// 일정 카드 및 검색 결과에서 공통으로 사용하는 D-Day 카운트다운 배지 위젯
class DdayBadge extends StatelessWidget {
  final String text;
  final Color color;

  const DdayBadge({
    super.key,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6.0,
        vertical: 2.0,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6.0),
        border: Border.all(
          color: color.withValues(alpha: 0.45),
          width: 0.8,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}