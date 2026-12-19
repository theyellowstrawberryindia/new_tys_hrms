/*
 *  Created by Yellow Strawberry LLP on 22/05/26, 3:47 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 22/05/26, 3:47 pm
 *
 */
import 'package:hrms_ys/app/shared/packages.dart';
import 'package:hrms_ys/app/shared/widgets/label.dart';

import '../controllers/auth_controller.dart';
import '../../../shared/widgets/glass_form_controls.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/company_social_links.dart';
import '../../../shared/widgets/common_textfield.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({this.accessMessage, super.key});

  final String? accessMessage;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthController get controller => Get.find<AuthController>();

  Animation<double>? _entrance;
  bool _noticeScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.accessMessage == null || _noticeScheduled) return;

    final entrance = ModalRoute.of(context)?.animation;
    if (entrance != _entrance) {
      _entrance?.removeStatusListener(_onEntranceStatus);
      _entrance = entrance;
      _entrance?.addStatusListener(_onEntranceStatus);
    }
    if (entrance == null || entrance.isCompleted) {
      _onEntranceStatus(AnimationStatus.completed);
    }
  }

  void _onEntranceStatus(AnimationStatus status) {
    final message = widget.accessMessage;
    if (status != AnimationStatus.completed ||
        _noticeScheduled ||
        message == null) {
      return;
    }
    _noticeScheduled = true;
    _entrance?.removeStatusListener(_onEntranceStatus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Toast.error(message: message);
    });
  }

  @override
  void dispose() {
    _entrance?.removeStatusListener(_onEntranceStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = theme.scaffoldBackgroundColor;
    final isDark = theme.brightness == Brightness.dark;
    final labelStyle = AppTheme.textStyle(
      context: context,
      size: 14,
      weight: FontWeight.w600,
    );
    final secondaryStyle = AppTheme.textStyle(
      context: context,
      size: 12,
      color: colors.onSurfaceVariant,
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [
              Color.alphaBlend(
                colors.primary.withValues(
                  alpha:
                      (isDark ? .15 : .14) *
                      AppTheme.yellowBackgroundOpacityScale,
                ),
                background,
              ),
              background,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            isDark ? AssetPath.logoDarkMode : AssetPath.logo,
                            width: 220,
                          ),
                          const SizedBox(height: 28),
                          GlassSurface(
                            padding: const EdgeInsets.all(20),
                            child: Form(
                              key: controller.loginKey,
                              child: GetBuilder<AuthController>(
                                builder: (controller) => Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Label(text: "Username", style: labelStyle),
                                    const SizedBox(height: 8),
                                    CommonTextField(
                                      controller: controller.emailController,
                                      hintText: "Enter your work email",
                                      focusNode: controller.emailFocus,
                                      isFocused: controller.isEmailFocused,
                                      isEmail: true,
                                      validator: controller.validateEmail,
                                    ),
                                    const SizedBox(height: 18),
                                    Label(text: "Password", style: labelStyle),
                                    const SizedBox(height: 8),
                                    CommonTextField(
                                      controller: controller.passwordController,
                                      hintText: "8 digit password",
                                      isPassword: true,
                                      focusNode: controller.passwordFocus,
                                      isFocused: controller.isPasswordFocused,
                                      isPasswordVisible:
                                          controller.isPasswordVisible,
                                      validator: controller.validatePassword,
                                      onEyeTap:
                                          controller.togglePasswordVisibility,
                                    ),
                                    const SizedBox(height: 24),
                                    GlassFormButton(
                                      label: "Login",
                                      onPressed: controller.login,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text("FOLLOW US ON", style: secondaryStyle),
                          const SizedBox(height: 12),
                          const CompanySocialLinks(),
                          const SizedBox(height: 12),
                          Text(controller.appVersion, style: secondaryStyle),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
