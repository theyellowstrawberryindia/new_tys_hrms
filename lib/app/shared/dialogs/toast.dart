/*
 *  Created by Yellow Strawberry LLP on 23/05/26, 1:26 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 23/05/26, 1:26 pm
 *
 */

import '../packages.dart';
import '../widgets/glass_surface.dart';

class Toast {
  Toast(String s, String t);

  static void success({required String message}) {
    _show(message, Colors.green, Icons.check_circle_outline_rounded);
  }

  static void warning({required String message}) {
    _show(message, Colors.orange, Icons.info_outline_rounded);
  }

  static void error({required String message}) {
    _show(message, Colors.redAccent, Icons.error_outline_rounded);
  }

  static void action(
    String message, {
    VoidCallback? onAction,
    String? actionName = 'Action',
  }) {
    _show(
      message,
      AppColor.kPrimaryColor,
      Icons.info_outline_rounded,
      onAction: onAction,
      actionLabel: (actionName ?? 'Action').toUpperCase(),
    );
  }

  static void _show(
    String message,
    Color tint,
    IconData icon, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final context = Get.context;
    final reduceMotion =
        context != null && MediaQuery.disableAnimationsOf(context);

    Get.closeAllSnackbars();
    Get.showSnackbar(
      GetSnackBar(
        messageText: Builder(
          builder: (context) => Semantics(
            liveRegion: true,
            child: GlassSurface(
              radius: BorderRadius.circular(18),
              tint: tint,
              frosted: true,
              subtleShadow: true,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      GlassIconTile(
                        size: 32,
                        tint: tint,
                        child: Icon(icon, color: tint, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          message,
                          style: AppTheme.textStyle(
                            context: context,
                            weight: FontWeight.w600,
                          ).copyWith(height: 1.35),
                        ),
                      ),
                    ],
                  ),
                  if (actionLabel != null)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: onAction,
                        style: glassSecondaryButtonStyle(
                          context,
                          foreground: AppTheme.iconColor(context),
                        ),
                        child: Text(actionLabel),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        maxWidth: 560,
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        duration: Duration(seconds: actionLabel == null ? 3 : 4),
        animationDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 180),
        snackPosition: SnackPosition.TOP,
        dismissDirection: DismissDirection.up,
      ),
    );
  }
}
