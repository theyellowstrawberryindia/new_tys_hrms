import '../../../core/utils/app_storage.dart';
import '../../../shared/packages.dart';

/// Keeps attendance controls synchronized with the saved device setting.
class BiometricAttendanceSetting extends StatefulWidget {
  const BiometricAttendanceSetting({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    bool enabled,
    ValueChanged<bool> onChanged,
  )
  builder;

  @override
  State<BiometricAttendanceSetting> createState() =>
      _BiometricAttendanceSettingState();
}

class _BiometricAttendanceSettingState
    extends State<BiometricAttendanceSetting> {
  final _storage = AppStorage.instance;
  late final VoidCallback _unsubscribe;

  @override
  void initState() {
    super.initState();
    _unsubscribe = _storage.listenToAttendanceBiometrics((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _unsubscribe();
    super.dispose();
  }

  Future<void> _setEnabled(bool enabled) async {
    try {
      await _storage.setAttendanceBiometricsEnabled(enabled);
    } catch (_) {
      if (mounted) {
        Toast.error(
          message: "Couldn’t save your biometric attendance setting.",
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _storage.attendanceBiometricsEnabled,
    _setEnabled,
  );
}
