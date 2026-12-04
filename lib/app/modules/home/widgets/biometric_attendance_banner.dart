import '../../../shared/packages.dart';
import '../../attendance/widgets/biometric_attendance_setting.dart';
import 'home_attendance_card.dart';

class BiometricAttendanceBanner extends StatelessWidget {
  const BiometricAttendanceBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BiometricAttendanceSetting(
      builder: (context, enabled, onChanged) {
        if (enabled) return const SizedBox.shrink();

        final accent = AppTheme.iconColor(context);
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: HomeAttendanceCard(
            child: Row(
              children: [
                Icon(Icons.fingerprint, color: accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Use Face ID or fingerprint for attendance',
                    style: AppTheme.textStyle(
                      context: context,
                      size: 12,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onChanged(true),
                  child: Text(
                    'Enable',
                    style: AppTheme.textStyle(
                      context: context,
                      size: 12,
                      weight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
