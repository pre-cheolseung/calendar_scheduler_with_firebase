import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/auth_repository.dart';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ScheduleRepository {
  final _dio = Dio();   // Dio 인스턴스 생성
  final _storage = const FlutterSecureStorage();
  //* Emulator *//
  // Android에서는 10.0.2.2가 localhost에 해당
  // final _targetUrl = 'http://${Platform.isAndroid ? '10.0.2.2' : 'localhost'}:3000/schedule';
  //* Android 실제 기기 + ADB Reverse *//
  // 백엔드 서버가 켜진 새 터미널에서 'adb reverse tcp:3000 tcp:3000' 입력하고 성공하면 '3000' 출력
  final _targetUrl = 'http://localhost:3000/schedule';
  //* iOS 실제 기기 *//
  // 터미널에서 'ipconfig getifaddr en0' 입력하고 IP 확인
  // final _targetUrl = 'http://[Mac IP Address]:3000/schedule';

  ScheduleRepository() {
    // 401 인증 만료 에러 발생 시 자동으로 토큰 재발급 후 재요청하는 인터셉터
    _dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          if (error.response?.statusCode == 401) {
            final refreshToken = await _storage.read(key: 'REFRESH_TOKEN');

            if (refreshToken != null) {
              try {
                // 새 토큰 발급
                final tokens = await AuthRepository().rotateTokens(
                  refreshToken: refreshToken,
                );

                // 새 토큰 저장
                await _storage.write(
                  key: 'REFRESH_TOKEN',
                  value: tokens.refreshToken,
                );
                await _storage.write(
                  key: 'ACCESS_TOKEN',
                  value: tokens.accessToken,
                );

                // 실패했던 원래 요청의 헤더에 새 accessToken을 갈아끼워 재전송
                final options = error.requestOptions;
                options.headers['authorization'] = 'Bearer ${tokens.accessToken}';

                final retryResponse = await _dio.fetch(options);
                return handler.resolve(retryResponse);
              } catch (e) {
                return handler.next(error);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  // 특정 날짜의 일정 목록 조회
  Future<List<ScheduleModel>> getSchedules({
    required DateTime date,
    required String accessToken,
  }) async {
    final resp = await _dio.get(
      _targetUrl,
      // Query 매개변수
      queryParameters: {
        'date': '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}',
      },
      options: Options(
        headers: {
          'authorization': 'Bearer $accessToken',
        },
      ),
    );

    // 모델 인스턴스로 데이터 매핑
    return resp.data.map<ScheduleModel>(
      (x) => ScheduleModel.fromJson(
        json: x,
      ),
    ).toList();
  }

  // 새 일정 생성 후 발급된 ID 반환
  Future<String> createSchedule({
    required ScheduleModel schedule,
    required String accessToken,
  }) async {
    try {
      final json = schedule.toJson();
      final resp = await _dio.post(
        _targetUrl,
        data: json,
        options: Options(
          headers: {
          'authorization': 'Bearer $accessToken',
          },
        ),
      );

      // debugPrint('Server actual response data: ${resp.data}');
      return resp.data['id'].toString();   // 숫자 및 문자 상관없이 String으로 안전 변환
    } catch (e) {
      // debugPrint('Server communication error occurred: $e');
      rethrow;
    }
  }

  // 일정 삭제 후 삭제된 ID 반환
  Future<String> deleteSchedule({
    required String id,
    required String accessToken,
  }) async {
    final resp = await _dio.delete(
      _targetUrl,
      data: {
        'id': id,   // 삭제할 ID 값
      },
      options: Options(
        headers: {
          'authorization': 'Bearer $accessToken',
        },
      ),
    );

    return resp.data['id'].toString();   // 삭제된 ID 값 반환
  }
}