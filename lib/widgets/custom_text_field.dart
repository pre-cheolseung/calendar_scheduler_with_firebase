import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';

class CustomTextField extends StatelessWidget {
  final FocusNode? focusNode;   // FocusNode 관련 속성
  final bool autofocus;   // 바텀 시트가 열릴 때 키보드가 바로 올라오게 만드는 속성
  final String label;   // 텍스트 필드 제목
  final bool isTime;   // 시간을 선택하는 텍스트 필드인지 여부
  final FormFieldSetter<String> onSaved;   // 폼 저장 시 실행할 함수
  final FormFieldValidator<String> validator;   // 폼 검증 시 실행할 함수
  final ValueChanged<String>? onChanged;   // 실시간 입력 감지 함수
  final String? initialValue;   // 수정 시 기존 값을 불러오기 위한 초깃값

  const CustomTextField({
    super.key,
    this.focusNode,
    this.autofocus = false,
    required this.label,
    required this.isTime,
    required this.onSaved,
    required this.validator,
    this.onChanged,
    this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final l10n = AppLocalizations.of(context)!;

    // 공통 테두리 스타일 정의
    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),   // 둥근 모서리
      borderSide: BorderSide.none,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: accentColor,
            fontSize: 13.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6.0),   // 라벨과 입력창 사이 여백
        TextFormField(
          focusNode: focusNode,   // FocusNode 관련 속성
          autofocus: autofocus,   // 바텀 시트가 열릴 때 키보드가 바로 올라오게 만드는 속성
          onSaved: onSaved,   // 폼 저장 시 실행할 함수
          validator: validator,   // 폼 검증 시 실행할 함수
          onChanged: onChanged,   // 실시간 입력 감지 함수
          initialValue: initialValue,
          cursorColor: accentColor,   // 커서도 테마 포인트 컬러로 통일
          // Content(여러 줄)일 때 글자가 상단부터 시작하도록 정렬
          textAlignVertical: isTime ? TextAlignVertical.center : TextAlignVertical.top,
          keyboardType: isTime ? TextInputType.number : TextInputType.multiline,
          minLines: 1,
          maxLines: isTime ? 1 : 3,   // 내용이 길어지면 최대 3줄까지만 확장
          expands: false,   // 스크롤 영역 안에서 에러가 나지 않도록 false로 변경
          inputFormatters: isTime
              ? [
                  FilteringTextInputFormatter.digitsOnly,
                ]
              : [],
          style: TextStyle(
            fontSize: 15.0,
            color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark ? darkFieldFillColor : surfaceColor,
            isDense: true,   // 기본 여백 축소
            // 내부 여백을 넉넉하게 주어 답답함 해소
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: isTime ? 10.0 : 14.0,
            ),
            hintText: isTime ? '0 ~ 24' : l10n.enterContentError,
            hintStyle: TextStyle(
              color: isDark ? Colors.white38 : Colors.grey.shade400,
              fontSize: 14.0,
            ),
            suffixText: isTime ? l10n.oclockSuffix : null,
            suffixStyle: TextStyle(
              color: isDark ? Colors.white60 : Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
            // 상태별 테두리 스타일
            border: baseBorder,
            enabledBorder: baseBorder,
            focusedBorder: baseBorder.copyWith(
              borderSide: BorderSide(
                color: accentColor,   // 터치(포커스) 시 테마 포인트 컬러 강조
                width: 1.5,
              ),
            ),
            errorBorder: baseBorder.copyWith(
              borderSide: const BorderSide(
                color: Colors.redAccent,
                width: 1.0,
              ),
            ),
            // 에러 상태에서 포커스(터치)했을 때도 둥근 빨간 테두리 유지
            focusedErrorBorder: baseBorder.copyWith(
              borderSide: const BorderSide(
                color: Colors.redAccent,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}