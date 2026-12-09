import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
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
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final fillColor = isDark ? darkFieldFillColor : const Color(0xFFF5F6F8);
    final provider = context.watch<ScheduleProvider>();
    final results = provider.searchSchedules(_query);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,   // 라이트 및 다크 모드 카드 배경색 자동 적용
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 16.0),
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
                      onPressed: () => Navigator.of(context).pop(),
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
                hintText: 'Search schedules...',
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
            const SizedBox(height: 16.0),
            // 검색 결과 리스트
            Expanded(
              child: _query.trim().isEmpty
                  ? Center(
                      child: Text(
                        'Enter a keyword to search!',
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
                            'No matching schedules found!',
                            style: TextStyle(
                              color: isDark
                                  ? darkSubTextColor
                                  : Colors.grey.shade500,
                            ),
                          ),
                        )
                      : ListView.separated(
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
    );
  }

  // 검색 결과 카드 위젯
  Widget _buildResultTile(
    BuildContext context,
    ScheduleProvider provider,
    ScheduleModel item,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final formattedDate = DateFormat('yyyy-MM-dd (E)', 'en_US').format(item.date);
    final timeRange =
        '${item.startTime.toString().padLeft(2, '0')}:00 - ${item.endTime.toString().padLeft(2, '0')}:00';

    return InkWell(
      onTap: () {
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
                : Colors.grey.shade200
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$formattedDate  ·  $timeRange',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    item.content,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.92)
                          : Colors.black87,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark ? darkSubTextColor : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}