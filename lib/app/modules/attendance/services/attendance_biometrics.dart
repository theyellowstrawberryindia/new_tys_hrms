import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class AttendanceBiometrics {
  AttendanceBiometrics({LocalAuthentication? authentication})
    : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  Future<bool> verify({required bool checkingOut}) async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.android)) {
      return false;
    }

    try {
      if (!await _authentication.canCheckBiometrics ||
          (await _authentication.getAvailableBiometrics()).isEmpty) {
        return false;
      }

      return await _authentication.authenticate(
        localizedReason: checkingOut
            ? 'Verify your identity to check out.'
            : 'Verify your identity to check in.',
        biometricOnly: true,
      );
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
