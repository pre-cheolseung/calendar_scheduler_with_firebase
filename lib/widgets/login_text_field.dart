import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

class LoginTextField extends StatelessWidget {
  final FormFieldSetter<String?> onSaved;
  final FormFieldValidator<String?> validator;
  final String? hintText;
  final bool obscureText;
  final TextInputType? keyboardType;   // 키보드 종류 매개변수
  final TextInputAction? textInputAction;   // 키보드 다음/완료 버튼 설정
  final TextEditingController? controller;   // 이메일 저장 컨트롤러 매개변수

  const LoginTextField({
    super.key,

    required this.onSaved,
    required this.validator,
    this.hintText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      cursorColor: SECONDARY_COLOR,
      onSaved: onSaved,   // 텍스트 필드 값을 저장할 때 실행하는 함수
      validator: validator,   // 텍스트 필드 값을 검증할 때 실행하는 함수
      obscureText: obscureText,   // 텍스트 필드에 입력된 값이 true일 경우 보이지 않도록 설정 (비밀번호 텍스트 필드 등에 유용)
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      controller: controller,
      decoration: InputDecoration(
        hintText: hintText,   // 텍스트 필드에 아무것도 입력하지 않았을 때 보여주는 힌트 문자
        filled: true,   // 배경색 채우기 활성화
        fillColor: TEXT_FIELD_FILL_COLOR,
        // 활성화된 상태의 보더
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(
            color: TEXT_FIELD_FILL_COLOR,
          ),
        ),
        // 포커스된 상태의 보더
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(
            color: SECONDARY_COLOR,
          ),
        ),
        // 에러 상태의 보더
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(
            color: ERROR_COLOR,
          ),
        ),
        // 포커스된 상태에서 에러가 났을 때 보더
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(
            color: ERROR_COLOR,
          ),
        ),
      ),
    );
  }
}