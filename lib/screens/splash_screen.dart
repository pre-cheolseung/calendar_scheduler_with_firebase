import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/screens/auth_screen.dart';
import 'package:calendar_scheduler/screens/home_screen.dart';

import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    
    _checkAutoLogin();
  }

  Future<void> _checkAutoLogin() async {
    final provider = context.read<ScheduleProvider>();
    final isLoggedIn = await provider.autoLogin();

    if (!mounted) return;

    if (isLoggedIn) {
      // 자동 로그인 성공 시 백그라운드 월간 마커 로딩 시작 후 홈 화면으로 교체 이동
      provider.getSchedulesForMonth(provider.selectedDate);

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      // 저장된 토큰이 없으면 로그인 화면으로 교체 이동
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/img/logo.png',
              width: MediaQuery.of(context).size.width * 0.38,
            ),
            const SizedBox(height: 32.0),
            const CircularProgressIndicator(
              color: PRIMARY_COLOR,
            ),
          ],
        ),
      ),
    );
  }
}