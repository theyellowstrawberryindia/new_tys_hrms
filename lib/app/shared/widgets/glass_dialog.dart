import 'dart:ui';

import '../packages.dart';
import 'glass_surface.dart';

class GlassDialog extends StatelessWidget {
  const GlassDialog({super.key, required this.child, this.tint});

  final Widget child;
  final Color? tint;

  static Future<T?> show<T>(Widget content, {bool barrierDismissible = true}) {
    final context = Get.context;
    final reduceMotion =
        context != null && MediaQuery.disableAnimationsOf(context);
    return Get.dialog<T>(
      content,
      barrierColor: Colors.black.withValues(alpha: .22),
      barrierDismissible: barrierDismissible,
      useSafeArea: false,
      transitionDuration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 160),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        SafeArea(
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: GlassSurface(
                tint: tint,
                emphasized: true,
                radius: const BorderRadius.all(Radius.circular(26)),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
