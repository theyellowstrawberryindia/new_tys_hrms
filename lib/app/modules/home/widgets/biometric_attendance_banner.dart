import '../../../shared/packages.dart';
import '../../attendance/widgets/biometric_attendance_setting.dart';

class BiometricAttendanceBanner extends StatelessWidget {
  const BiometricAttendanceBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BiometricAttendanceSetting(
      builder: (context, enabled, onChanged) {
        if (enabled) return const SizedBox.shrink();

        final colors = Theme.of(context).colorScheme;
        final accent = AppColor.kPrimaryColor;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                accent.withValues(alpha: .15),
                colors.surface,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: .45)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: Row(
                children: [
                  Icon(
                    Icons.fingerprint,
                    size: 19,
                    color: AppTheme.iconColor(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Biometric attendance',
                      style: AppTheme.textStyle(
                        context: context,
                        size: 12,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: () => onChanged(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: AppColor.kLightTextColor,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(0, 30),
                    ),
                    child: Text(
                      'Enable',
                      style: AppTheme.textStyle(
                        context: context,
                        size: 12,
                        weight: FontWeight.w700,
                        color: AppColor.kLightTextColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
