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
import '../../auth/views/session_verification_failure.dart';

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
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _verificationUnavailable
          ? Center(
              child: SessionVerificationFailure(
                onRetry: _restoreSession,
                onSignOut: () => _showSignIn(clearSession: true),
              ),
            )
          : const _SplashLogo(),
    );
  }
}

class _SplashLogo extends StatelessWidget {
  const _SplashLogo();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;
    final background = theme.scaffoldBackgroundColor;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: .75,
          colors: [
            Color.alphaBlend(
              accent.withValues(
                alpha:
                    (isDark ? .17 : .12) *
                    AppTheme.yellowBackgroundOpacityScale,
              ),
              background,
            ),
            background,
          ],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 800),
              builder: (context, progress, child) {
                final scale =
                    .94 + .06 * Curves.easeOutCubic.transform(progress);
                final sweep = reduceMotion ? 0.0 : -2 + 4 * progress;
                final highlight = LinearGradient(
                  begin: Alignment(sweep - .42, -.35),
                  end: Alignment(sweep + .42, .35),
                  stops: const [0, .42, .6, 1],
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: isDark ? .24 : .42),
                    accent.withValues(alpha: .16),
                    Colors.transparent,
                  ],
                );
                return Transform.scale(
                  scale: scale,
                  child: ShaderMask(
                    blendMode: BlendMode.srcATop,
                    shaderCallback: highlight.createShader,
                    child: child,
                  ),
                );
              },
              child: Image.asset(
                isDark ? AssetPath.logoDarkMode : AssetPath.logo,
                width: 320,
                fit: BoxFit.contain,
                semanticLabel: 'TYS HRMS',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
