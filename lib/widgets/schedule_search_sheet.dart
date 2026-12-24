import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/auth_provider.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/widgets/category_filter_bar.dart';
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
  String? _selectedCategoryFilter;   // null = 전체, 'google' = 구글, '8B5CF6' 등
  String _statusFilter = 'all';   // 'all' = 전체, 'incomplete' = 미완료, 'completed' = 완료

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
    final isGoogleUser = context.watch<AuthProvider>().isGoogleUser;
    final hasActiveFilter = _selectedCategoryFilter != null || _statusFilter != 'all';
    final hasSearchCondition = _query.trim().isNotEmpty || hasActiveFilter;

    // 검색어가 있으면 키워드 검색, 없으면(필터만 선택된 경우) 전체 캐시에서 중복 없이 수집
    final List<ScheduleModel> baseResults;
    if (_query.trim().isNotEmpty) {
      baseResults = provider.searchSchedules(_query);
    } else if (hasActiveFilter) {
      final seenIds = <String>{};
      final all = <ScheduleModel>[];
      for (final list in provider.cache.values) {
        for (final item in list) {
          if (seenIds.add(item.id)) all.add(item);
        }
      }
      all.sort((a, b) {
        final d = a.date.compareTo(b.date);
        if (d != 0) return d;
        return (a.startTime * 60 + a.startMinute)
            .compareTo(b.startTime * 60 + b.startMinute);
      });
      baseResults = all;
    } else {
      baseResults = [];
    }

    // 카테고리 태그 필터 + 완료 상태 필터 동시 적용
    final results = baseResults.where((item) {
      if (!CategoryFilterBar.matchesFilter(item, _selectedCategoryFilter)) {
        return false;
      }
      if (_statusFilter == 'incomplete' && item.isDone) return false;
      if (_statusFilter == 'completed' && !item.isDone) return false;
      return true;
    }).toList();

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
              const SizedBox(height: 10.0),
              // 기존 홈 화면과 동일한 카테고리(색상 태그 & Google) 필터 바
              Transform.translate(
                offset: const Offset(-16.0, 0),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: CategoryFilterBar(
                    selectedFilter: _selectedCategoryFilter,
                    showGoogleFilter: isGoogleUser,
                    onFilterChanged: (filter) {
                      setState(() => _selectedCategoryFilter = filter);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              // 완료 상태 필터 칩 + 검색 결과 개수 표시 줄
              Row(
                children: [
                  ...<({String value, String label})>[
                    (value: 'all', label: l10n.statusAll),
                    (value: 'incomplete', label: l10n.statusIncomplete),
                    (value: 'completed', label: l10n.statusCompleted),
                  ].map((opt) {
                    final selected = _statusFilter == opt.value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: GestureDetector(
                        onTap: () => setState(() => _statusFilter = opt.value),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 6.0,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? accentColor
                                : (isDark
                                    ? const Color(0xFF26262E)
                                    : const Color(0xFFF5F6F8)),
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(
                              color: selected
                                  ? accentColor
                                  : (isDark
                                      ? const Color(0xFF3A3A46)
                                      : Colors.grey.shade200),
                            ),
                          ),
                          child: Text(
                            opt.label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              color: selected
                                  ? (isDark
                                      ? const Color(0xFF121216)
                                      : Colors.white)
                                  : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const Spacer(),
                  // 검색어가 있을 때만 검색 결과 개수 표시
                  if (hasSearchCondition && results.isNotEmpty)
                    Text(
                      l10n.searchResultsFound(results.length),
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: mutedTextColor,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10.0),
              // 검색 결과 리스트
              Expanded(
                child: !hasSearchCondition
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