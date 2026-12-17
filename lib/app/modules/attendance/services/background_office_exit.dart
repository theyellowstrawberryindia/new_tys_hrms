import 'package:flutter/services.dart';

typedef OfficeBoundaryEvent = ({DateTime observedAt, bool outside});

class BackgroundOfficeExit {
  static const _channel = MethodChannel('com.tys.hrms/office_exit');

  static Future<bool> hasAccess() async =>
      await _call<bool>('hasAccess') ?? false;

  static Future<void> requestAccess() => _call<void>('requestAccess');

  static Future<void> stop() => _call<void>('stop');

  static Future<OfficeBoundaryEvent?> monitor({
    required int employeeId,
    required int attendanceId,
    required DateTime checkedInAt,
    required double latitude,
    required double longitude,
  }) async {
    final id =
        'hrms-office-$employeeId-$attendanceId-'
        '${checkedInAt.millisecondsSinceEpoch}-$latitude-$longitude';
    final started = await _call<bool>('start', {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'radius': 100.0,
      'expiresAt': checkedInAt
          .add(const Duration(hours: 24))
          .millisecondsSinceEpoch,
    });
    if (started != true) return null;
    final event = await _call<Map<Object?, Object?>>('latest', {'id': id});
    final timestamp = event?['timestamp'];
    final outside = event?['outside'];
    if (timestamp is! int || outside is! bool) return null;
    return (
      observedAt: DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true),
      outside: outside,
    );
  }

  static Future<T?> _call<T>(
    String method, [
    Map<String, Object>? arguments,
  ]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
