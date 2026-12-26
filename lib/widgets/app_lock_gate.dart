import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/services/app_lock_service.dart';

class AppLockGate extends StatefulWidget {
  final Widget child;

  const AppLockGate({
    super.key,
    required this.child,
  });

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  bool _isLocked = false;
  bool _isAuthenticating = false;
  bool _wasInBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkInitialLock();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _checkInitialLock() async {
    final enabled = await AppLockService.instance.isLockEnabled();
    if (!enabled || !mounted) return;

    final hasSecurity = await AppLockService.instance.hasDeviceSecurity();
    if (!hasSecurity) {
      await AppLockService.instance.setLockEnabled(false);
      return;
    }

    if (!mounted) return;
    setState(() => _isLocked = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _triggerAuth());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _wasInBackground = true;
    } else if (state == AppLifecycleState.resumed && _wasInBackground) {
      _wasInBackground = false;
      _onAppResumed();
    }
  }

  Future<void> _onAppResumed() async {
    if (_isAuthenticating) return;
    final enabled = await AppLockService.instance.isLockEnabled();
    if (!enabled || !mounted) return;

    final hasSecurity = await AppLockService.instance.hasDeviceSecurity();
    if (!hasSecurity) {
      await AppLockService.instance.setLockEnabled(false);
      if (mounted && _isLocked) {
        setState(() => _isLocked = false);
      }
      return;
    }

    if (!mounted) return;
    setState(() => _isLocked = true);
    await _triggerAuth();
  }

  Future<void> _triggerAuth() async {
    if (_isAuthenticating || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final reason = l10n?.appLockAuthReason ?? 'Authenticate to access your schedules!';

    _isAuthenticating = true;
    try {
      final result = await AppLockService.instance.authenticate(
        reason,
        signInTitle: l10n?.appLockUnlockButton ?? 'Unlock',
        cancelButton: l10n?.cancel ?? 'Cancel',
      );
      if (result == AppLockAuthResult.notAvailable) {
        await AppLockService.instance.setLockEnabled(false);
      }
      if ((result == AppLockAuthResult.success ||
              result == AppLockAuthResult.notAvailable) &&
          mounted) {
        setState(() => _isLocked = false);
      }
    } finally {
      _isAuthenticating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final l10n = AppLocalizations.of(context);

    return Stack(
      children: [
        widget.child,
        if (_isLocked)
          Positioned.fill(
            child: Material(
              color: isDark ? const Color(0xFF121216) : Colors.white,
              child: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72.0,
                        height: 72.0,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_outline_rounded,
                          color: accentColor,
                          size: 36.0,
                        ),
                      ),
                      const SizedBox(height: 18.0),
                      Text(
                        l10n?.appLockScreenTitle ?? 'App is Locked!',
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 18.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      ElevatedButton.icon(
                        onPressed: _triggerAuth,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: isDark ? const Color(0xFF121216) : Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 12.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        icon: const Icon(
                          Icons.fingerprint_rounded,
                          size: 20.0,
                        ),
                        label: Text(
                          l10n?.appLockUnlockButton ?? 'Unlock',
                          style: const TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}