/*
 *  Created by Yellow Strawberry LLP on 22/05/26, 3:46 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 22/05/26, 3:46 pm
 *
 */

import 'package:hrms_ys/app/modules/dashboard/bindings/dashboard_binding.dart';
import 'package:hrms_ys/app/shared/packages.dart';
import 'package:hrms_ys/app/modules/auth/views/auth_screen.dart';
import 'package:hrms_ys/app/modules/dashboard/views/dashboard_screen.dart';

import '../../../core/utils/app_storage.dart';
import '../../../core/services/session_access.dart';
import '../../auth/bindings/auth_binding.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({this.sessionAccess, super.key});

  final SessionAccess? sessionAccess;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _verificationUnavailable = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), _restoreSession);
  }

  Future<void> _restoreSession() async {
    if (!mounted) return;
    if (!AppStorage.isLoggedIn()) {
      _showSignIn();
      return;
    }
    setState(() => _verificationUnavailable = false);
    final token = AppStorage.getUserToken();
    try {
      await (widget.sessionAccess ?? SessionAccess.instance).verify(token);
      if (!mounted) return;
      if (!AppStorage.isLoggedIn() || AppStorage.getUserToken() != token) {
        return;
      }
      Get.offAll(
        () => const DashboardScreen(),
        binding: DashboardBinding(),
        transition: Transition.fadeIn,
      );
    } on SessionAccessFailure catch (failure) {
      if (!mounted) return;
      if (!AppStorage.isLoggedIn() || AppStorage.getUserToken() != token) {
        return;
      }
      if (failure == SessionAccessFailure.unavailable) {
        setState(() => _verificationUnavailable = true);
      } else {
        _showSignIn(message: failure.message, clearSession: true);
      }
    }
  }

  void _showSignIn({String? message, bool clearSession = false}) {
    if (clearSession) AppStorage.instance.clearAll();
    Get.offAll(
      () => AuthScreen(accessMessage: message),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: _verificationUnavailable
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      SessionAccessFailure.unavailable.message,
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: _restoreSession,
                      child: const Text('Retry'),
                    ),
                    TextButton(
                      onPressed: () => _showSignIn(clearSession: true),
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              )
            : TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.5, end: 1.0),
                duration: const Duration(seconds: 1),
                curve: Curves.easeInOut,
                builder: (context, scale, child) {
                  return Transform.scale(scale: scale, child: child);
                },
                child: Image.asset(
                  Get.isDarkMode ? AssetPath.logoDarkMode : AssetPath.logo,
                  width: 320,
                ),
              ),
      ),
    );
  }
}
