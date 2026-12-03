import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/modules/attendance/services/attendance_biometrics.dart';
import 'package:local_auth/local_auth.dart';

class _UnavailableBiometrics extends LocalAuthentication {
  @override
  Future<bool> get canCheckBiometrics async => false;
}

class _FailingBiometrics extends LocalAuthentication {
  @override
  Future<bool> get canCheckBiometrics async =>
      throw PlatformException(code: 'unavailable');
}

void main() {
  test('unsupported device can continue with standard attendance', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final biometrics = AttendanceBiometrics(
      authentication: _UnavailableBiometrics(),
    );
    expect(await biometrics.verify(checkingOut: false), isFalse);
  });

  test('platform error can continue with standard attendance', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final biometrics = AttendanceBiometrics(
      authentication: _FailingBiometrics(),
    );
    expect(await biometrics.verify(checkingOut: true), isFalse);
  });
}
