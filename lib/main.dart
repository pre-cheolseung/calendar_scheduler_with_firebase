import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:calendar_scheduler/firebase_options.dart'; 
import 'package:calendar_scheduler/providers/auth_provider.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/repositories/auth_repository.dart';
import 'package:calendar_scheduler/repositories/schedule_repository.dart';
import 'package:calendar_scheduler/screens/splash_screen.dart';

import 'package:firebase_core/firebase_core.dart'; 
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();   // 플러터 프레임워크가 앱을 실행할 준비가 될 때까지 대기

  // SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);   // 화면 전체(Edge-to-Edge) 영역까지 앱이 그려지도록 설정
  // 상단 상태바 및 하단 내비게이션바 설정
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,   // 상단 상태바 투명
      // statusBarIconBrightness: Brightness.light,    상단 상태바 아이콘 색상 (밝게: light, 어둡게: dark)
      systemNavigationBarColor: Colors.transparent,   // 하단 내비게이션바 투명
      systemNavigationBarDividerColor: Colors.transparent,   // 하단 구분선 제거
      // systemNavigationBarIconBrightness: Brightness.light,   // 하단 내비게이션바 아이콘 색상 (밝게: light, 어둡게: dark)
    ),
  );
  // SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);   // 상단 상태바 및 하단 내비게이션바 숨김

  // Firebase 초기화
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await initializeDateFormatting();   // intl 패키지 초기화 (다국어화)

  runApp(
    MultiProvider(
      providers: [
        // Provider 하위 위젯에 제공
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authRepository: AuthRepository(),
          ),
        ),
        // Provider 하위 위젯에 제공
        ChangeNotifierProvider(
          create: (_) => ScheduleProvider(
            scheduleRepository: ScheduleRepository(),
          ),
        ),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,   // 우측 상단 DEBUG 빨간색 배너 삭제
        home: SplashScreen(),   // 초기 화면 SplashScreen
      ),
    ),
  );
}