import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/providers/auth_provider.dart';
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
    final authProvider = context.read<AuthProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();

    final isLoggedIn = await authProvider.autoLogin();
    if (!mounted) return;

    if (isLoggedIn) {
      await scheduleProvider.initTodaySchedule();
      if (!mounted) return;
      scheduleProvider.getSchedulesForMonth(scheduleProvider.selectedDate);

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,   // 라이트 -> 흰색, 다크 -> 딥차콜
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/img/logo.png',
              width: MediaQuery.of(context).size.width * 0.38,
            ),
            const SizedBox(height: 32.0),
            CircularProgressIndicator(
              color: isDark ? darkPrimaryColor : primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}