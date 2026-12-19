import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_dialog.dart';

class CommonAttendancePopup {
  static void show({required bool isLate, required String time}) {
    final accent = isLate ? AppColor.kErrorColor : AppColor.kSuccessColor;

    GlassDialog.show<void>(
      GlassDialog(
        tint: accent,
        child: Builder(
          builder: (context) {
            final scheme = Theme.of(context).colorScheme;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: accent.withValues(alpha: .12),
                  child: Icon(
                    isLate ? Icons.priority_high_rounded : Icons.check_rounded,
                    color: accent,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isLate ? 'You’re late today' : 'You’re on time!',
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    context: context,
                    size: 18,
                    weight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Clock in time: $time',
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    context: context,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Get.back<void>(),
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      textStyle: AppTheme.textStyle(
                        context: context,
                        size: 14,
                        weight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Okay'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      barrierDismissible: false,
    );
  }
}
