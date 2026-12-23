import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';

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
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final fillColor = isDark ? darkFieldFillColor : const Color(0xFFF5F6F8);
    final l10n = AppLocalizations.of(context)!;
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
                          FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
                          Navigator.of(context).pop();
                        },
                        icon: Icon(
                          Icons.close,
                          color: mutedTextColor,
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
                        color: mutedTextColor,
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

  // 검색 결과 카드 위젯 (상단 날짜 헤더 + 메인 화면과 동일한 ScheduleCard 재사용)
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
    final isKo = Localizations.localeOf(context).languageCode == 'ko';
    final formattedDate = DateFormat(
      'yyyy-MM-dd (E)',
      isKo ? 'ko_KR' : 'en_US',
    ).format(item.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 4.0),
          child: Text(
            formattedDate,
            style: TextStyle(
              color: isDark ? darkSubTextColor : subTextColor,
              fontSize: 12.0,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
            // 결과 탭 시 해당 날짜로 달력 이동 후 홈 화면으로 전환
            provider.changeSelectedDate(date: item.date);
            provider.getSchedules(date: item.date);
            Navigator.of(context).pop();
          },
          child: ScheduleCard(
            displayDate: item.date,
            startDate: item.date,
            endDate: item.endDate,
            startTime: item.startTime,
            endTime: item.endTime,
            startMinute: item.startMinute,
            endMinute: item.endMinute,
            content: item.content,
            checklistTotal: item.checklist.length,
            checklistDone: item.checklist.where((e) => e.isDone).length,
            location: item.location,
            memo: item.memo,
            tagColor: tagColor,
            isGoogleEvent: isGoogleEvent,
            hasReminder: item.reminderMinutes != null,
            isAllDay: item.isAllDay,
            isDone: item.isDone,
            ddayText: item.ddayTextFor(item.date),
            onToggleDone: () => provider.toggleScheduleDone(item),
          ),
        ),
      ],
    );
  }
}