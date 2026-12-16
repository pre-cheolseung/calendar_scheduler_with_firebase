import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ScheduleSearchSheet extends StatefulWidget {
  const ScheduleSearchSheet({super.key});

  @override
  State<ScheduleSearchSheet> createState() => _ScheduleSearchSheetState();
}

class _ScheduleSearchSheetState extends State<ScheduleSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final fillColor = isDark ? darkFieldFillColor : const Color(0xFFF5F6F8);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final provider = context.watch<ScheduleProvider>();
    final results = provider.searchSchedules(_query);

    return SafeArea(
      bottom: false,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,   // 라이트 및 다크 모드 카드 배경색 자동 적용
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16.0,
            12.0,
            16.0,
            bottomInset + 16.0, // 키보드 높이만큼 하단 여백 확보해 가려짐 및 오버플로우 방지,
          ),
          child: Column(
            children: [
              // 드래그 핸들 바 + 우측 닫기(X) 버튼
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 40.0,
                      height: 4.0,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2.0),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          Navigator.of(context).pop();
                        },
                        icon: Icon(
                          Icons.close,
                          color: isDark ? darkSubTextColor : subTextColor,
                          size: 22.0,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ],
                ),
              ),
              // 검색 입력창
              TextField(
                controller: _controller,
                autofocus: true,
                cursorColor: accentColor,
                onChanged: (val) {
                  setState(() {
                    _query = val;
                  });
                },
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  hintStyle: TextStyle(
                    color: isDark ? Colors.white38 : Colors.grey.shade400,
                    fontSize: 15.0,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: accentColor,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: isDark ? darkSubTextColor : Colors.grey,
                            size: 18.0,
                          ),
                          onPressed: () {
                            _controller.clear();
                            setState(() {
                              _query = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: fillColor,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              // 검색어가 있을 때만 검색 결과 개수 표시
              if (_query.trim().isNotEmpty && results.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.searchResultsFound(results.length),
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: isDark ? darkSubTextColor : subTextColor,
                      ),
                    ),
                  ),
                ),
              // 검색 결과 리스트
              Expanded(
                child: _query.trim().isEmpty
                    ? Center(
                        child: Text(
                          l10n.searchEnterKeyword,
                          style: TextStyle(
                            color: isDark
                                ? Colors.white38
                                : Colors.grey.shade400
                          ),
                        ),
                      )
                    : results.isEmpty
                        ? Center(
                            child: Text(
                              l10n.searchNoMatching,
                              style: TextStyle(
                                color: isDark
                                    ? darkSubTextColor
                                    : Colors.grey.shade500,
                              ),
                            ),
                          )
                        : ListView.separated(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            itemCount: results.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 8.0),
                            itemBuilder: (context, index) {
                              final item = results[index];
                              return _buildResultTile(context, provider, item);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 검색 결과 카드 위젯
  Widget _buildResultTile(
    BuildContext context,
    ScheduleProvider provider,
    ScheduleModel item,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isGoogleEvent = item.id.startsWith('google_');
    final tagColor = isGoogleEvent
        ? (isDark ? darkGoogleEventColor : googleEventColor)
        : hexToColor(item.colorHex, isDark: isDark);
    final ddayText = item.ddayTextFor(item.date);
    final isKo = Localizations.localeOf(context).languageCode == 'ko';
    final formattedDate = DateFormat(
      'yyyy-MM-dd (E)',
      isKo ? 'ko_KR' : 'en_US',
    ).format(item.date);
    final startStr =
        '${item.startTime.toString().padLeft(2, '0')}:${item.startMinute.toString().padLeft(2, '0')}';
    final endStr =
        '${item.endTime.toString().padLeft(2, '0')}:${item.endMinute.toString().padLeft(2, '0')}';
    final timeRange = '$startStr - $endStr';

    final hasLocation =
        item.location != null && item.location!.trim().isNotEmpty;
    final hasMemo = item.memo != null && item.memo!.trim().isNotEmpty;
    final mutedColor = isDark ? darkSubTextColor : subTextColor;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: item.isDone ? 0.55 : 1.0,
      child: InkWell(
        onTap: () {
          FocusScope.of(context).unfocus();   // 완료 버튼을 눌렀을 때 키보드부터 먼저 숨김
          // 결과 탭 시 해당 날짜로 달력 이동 후 홈 화면으로 전환
          provider.changeSelectedDate(date: item.date);
          provider.getSchedules(date: item.date);
          Navigator.of(context).pop();
        },
        borderRadius: BorderRadius.circular(12.0),
        child: Container(
          padding: const EdgeInsets.all(14.0),
          decoration: BoxDecoration(
            color: isDark ? darkFieldFillColor : const Color(0xFFF5F6F8),
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF3A3A46)
                  : Colors.grey.shade200,
            ),
          ),
          child: Row(
            children: [
              // 일정 색상 태그 세로 바
              Container(
                width: 4.0,
                height: (hasLocation || hasMemo) ? 54.0 : 38.0,
                decoration: BoxDecoration(
                  color: tagColor,
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$formattedDate  ·  $timeRange',
                            style: TextStyle(
                              color: tagColor,
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (ddayText != null) ...[
                          const SizedBox(width: 6.0),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6.0,
                              vertical: 2.0,
                            ),
                            decoration: BoxDecoration(
                              color: tagColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6.0),
                              border: Border.all(
                                color: tagColor.withValues(alpha: 0.45),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              ddayText,
                              style: TextStyle(
                                color: tagColor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      children: [
                        if (isGoogleEvent) ...[
                          Image.asset(
                            'assets/img/google_logo.png',
                            height: 15.0,
                            width: 15.0,
                          ),
                          const SizedBox(width: 6.0),
                        ],
                        Expanded(
                          child: Text(
                            item.content,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.92)
                                  : Colors.black87,
                              fontSize: 15.0,
                              fontWeight: FontWeight.w600,
                              decoration: item.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: mutedColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (hasLocation || hasMemo) ...[
                      const SizedBox(height: 4.0),
                      Text(
                        [
                          if (hasLocation) '📍 ${item.location!.trim()}',
                          if (hasMemo) '📝 ${item.memo!.trim()}',
                        ].join('  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 12.0,
                          decoration: item.isDone
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: mutedColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6.0),
              Icon(
                Icons.chevron_right,
                color: mutedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}