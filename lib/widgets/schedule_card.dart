import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

// 일정 위젯
class ScheduleCard extends StatelessWidget {
  final int startTime;
  final int endTime;
  final String content;
  final String? location;   // 장소 필드
  final String? memo;   // 메모 필드

  const ScheduleCard({
    super.key,
    required this.startTime,
    required this.endTime,
    required this.content,
    this.location,
    this.memo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: primaryColor,
          width: 1.0,
        ),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        // 높이를 내부 위젯들의 최대 높이로 설정
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 시작과 종료 시간을 보여주는 위젯
              _Time(
                startTime: startTime,
                endTime: endTime
              ),
              const SizedBox(width: 16.0),
              // 일정 내용을 보여주는 위젯
              _Content(
                content: content,
                location: location,
                memo: memo,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 시작과 종료 시간을 보여주는 위젯
class _Time extends StatelessWidget {
  final int startTime;   // 시작 시간
  final int endTime;   // 종료 시간

  const _Time({
    required this.startTime,
    required this.endTime,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      color: primaryColor,
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
    );

    // 시간을 위에서 아래로 배치
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${startTime.toString().padLeft(2, '0')}:00',   // 숫자가 두 자릿수가 안 되면 0을 삽입
          style: textStyle,
        ),
        Text(
          '${endTime.toString().padLeft(2, '0')}:00',   // 숫자가 두 자릿수가 안 되면 0을 삽입
          style: textStyle.copyWith(
            fontSize: 10.0,
          ),
        ),
      ],
    );
  }
}

// 일정 내용, 장소, 메모를 함께 보여주는 위젯
class _Content extends StatelessWidget {
  final String content;   // 내용
  final String? location;   // 장소 (선택)
  final String? memo;   // 메모 (선택)

  const _Content({
    required this.content,
    this.location,
    this.memo,
  });

  @override
  Widget build(BuildContext context) {
    final hasLocation = location != null && location!.isNotEmpty;
    final hasMemo = memo != null && memo!.isNotEmpty;
    
    // 최대한 넓게 확장
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,   // 세로 중앙 정렬
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 일정 내용
          Text(
            content,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          // 장소가 있을 때만 핀 아이콘 + 한 줄 요약 표시
          if (hasLocation) ...[
            const SizedBox(height: 4.0),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: subTextColor,
                  size: 13.0,
                ),
                const SizedBox(width: 4.0),
                Expanded(
                  child: Text(
                    location!,
                    style: const TextStyle(
                      color: subTextColor,
                      fontSize: 12.0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          // 메모가 있을 때만 메모 아이콘 + 한 줄 요약 표시
          if (hasMemo) ...[
            const SizedBox(height: 3.0),
            Row(
              children: [
                Icon(
                  Icons.notes_rounded,
                  color: subTextColor.withValues(alpha: 0.8),
                  size: 13.0,
                ),
                const SizedBox(width: 4.0),
                Expanded(
                  child: Text(
                    memo!,
                    style: TextStyle(
                      color: subTextColor.withValues(alpha: 0.8),
                      fontSize: 12.0,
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
}