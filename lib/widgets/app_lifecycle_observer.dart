import 'package:flutter/material.dart';

// 다른 앱이나 홈 화면으로 나갔다가 다시 우리 앱으로 돌아오는 순간을 감지해 원하는 동작을 실행해 주는 감시자 위젯
class AppLifecycleObserver extends StatefulWidget {
  final Widget child;
  final VoidCallback onResumed;

  const AppLifecycleObserver({
    super.key,
    required this.child,
    required this.onResumed,
  });

  @override
  State<AppLifecycleObserver> createState() => _AppLifecycleObserverState();
}

class _AppLifecycleObserverState extends State<AppLifecycleObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.onResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
