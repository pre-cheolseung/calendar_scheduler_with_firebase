import 'dart:convert';

import 'package:dio/dio.dart';

class AuthRepository {
  final _dio = Dio();   // Dio 인스턴스 생성
  //* Emulator *//
  // Android에서는 10.0.2.2가 localhost에 해당
  // final _targetUrl = 'http://${Platform.isAndroid ? '10.0.2.2' : 'localhost'}:3000/auth';
  //* Android 실제 기기 + ADB Reverse *//
  // 백엔드 서버가 켜진 새 터미널에서 'adb reverse tcp:3000 tcp:3000' 입력하고 성공하면 '3000' 출력
  final _targetUrl = 'http://localhost:3000/auth';
  //* iOS 실제 기기 *//
  // 터미널에서 'ipconfig getifaddr en0' 입력하고 IP 확인
  // final _targetUrl = 'http://[Mac IP Address]:3000/auth';

  // 로그인 로직
  Future<({String refreshToken, String accessToken})> login({
    required String email,
    required String password,
  }) async {
    final emailAndPassword = '$email:$password';   // 이메일:비밀번호 형태의 문자열 타입으로 구성
    Codec<String, String> stringToBase64 = utf8.fuse(base64);   // utf8 인코딩으로부터 base64로 변환할 수 있는 코덱 생성
    final encoded = stringToBase64.encode(emailAndPassword);   // emailAndPassword 변술를 base64로 인코딩
    // 인코딩된 문자열을 헤더에 담아서 로그인 요청
    final result = await _dio.post(
      '$_targetUrl/login/email',
      options: Options(
        headers: {
          'authorization': 'Basic $encoded',
        },
      ),
    );

    // record 타입으로 토큰을 반환
    return(
      refreshToken: result.data['refreshToken'] as String, 
      accessToken: result.data['accessToken'] as String
    );
  }

  // 회원가입 로직
  Future<({String refreshToken, String accessToken})> register({
    required String email,
    required String password,
  }) async {
    // 회원가입 URL에 이메일과 비밀번호를 POST 요청
    final result = await _dio.post(
      '$_targetUrl/register/email',
      data: {
        'email': email,
        'password': password,
      },
    );

    // record 타입으로 토큰을 반환
    return(
      refreshToken: result.data['refreshToken'] as String, 
      accessToken: result.data['accessToken'] as String
    );
  }

  // 한 번의 호출로 새 RefreshToken과 AccessToken을 동시에 병렬 발급
  Future<({String refreshToken, String accessToken})> rotateTokens({
    required String refreshToken,
  }) async {
    // 리프레시 토큰을 헤더에 저장
    final options = Options(
      headers: {
        'authorization': 'Bearer $refreshToken',
      },
    );

    // 두 엔드포인트를 동시에 호출해 각각의 토큰을 받아옴
    final results = await Future.wait([
      _dio.post('$_targetUrl/token/refresh', options: options),
      _dio.post('$_targetUrl/token/access', options: options),
    ]);

    return (
      refreshToken: results[0].data['refreshToken'] as String,
      accessToken: results[1].data['accessToken'] as String,
    );
  }
}