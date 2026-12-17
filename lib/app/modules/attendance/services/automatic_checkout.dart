import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import 'background_office_exit.dart';
import 'office_geofence.dart';

typedef CheckoutSession = ({int employeeId, int attendanceId});
typedef CheckoutSubmit = Future<CheckoutSyncResult> Function(
  AutomaticCheckoutEvent event,
);

enum CheckoutSyncResult { accepted, alreadyCheckedOut, rejected }

enum AutomaticCheckoutStatus { pending, confirmed, rejected }

class AutomaticCheckoutEvent {
  const AutomaticCheckoutEvent({
    required this.session,
    required this.exitedAt,
    required this.confirmedAt,
  });

  final CheckoutSession session;
  final DateTime exitedAt;
  final DateTime confirmedAt;

  String get id => 'office-exit-${session.employeeId}-${session.attendanceId}';

  Map<String, Object> toJson() => {
    'employee_id': session.employeeId,
    'attendance_id': session.attendanceId,
    'checkout_at': exitedAt.toUtc().toIso8601String(),
    'confirmed_at': confirmedAt.toUtc().toIso8601String(),
    'event_id': id,
    'source': 'office_exit',
  };
}

class AutomaticCheckout {
  // Enable once user-attendance supports explicit, idempotent checkout.
  static const enabled = false;
  static const requiredHours = Duration(hours: 9);
  static const _officeOffset = Duration(hours: 5, minutes: 30);

  static DateTime officeTime(DateTime time) => time.toUtc().add(_officeOffset);

  static DateTime? parseCheckIn(String? date, String? time) {
    if (date == null || time == null) return null;
    final clock = time.trim();
    if (clock == '00:00:00' || clock == '00:00') return null;
    final format = DateFormat(
      clock.length == 5 ? 'yyyy-MM-dd HH:mm' : 'yyyy-MM-dd HH:mm:ss',
    );
    try {
      return format
          .parseStrict('${date.trim()} $clock', true)
          .subtract(_officeOffset);
    } on FormatException {
      return null;
    }
  }

  static const gracePeriod = Duration(minutes: 5);
  static const exitRadius = 80.0;

  AutomaticCheckout({required this.submit, GetStorage? storage})
    : _storage = storage ?? GetStorage('automatic_office_checkout');

  final CheckoutSubmit submit;
  final GetStorage _storage;

  CheckoutSession? _observedSession;
  CheckoutSession? _remindedSession;
  DateTime? _observedCheckIn;
  DateTime? _firstOutside;
  DateTime? _lastSample;
  DateTime? _lastInside;
  bool _busy = false;

  Future<void> get ready => _storage.initStorage;

  String _key(CheckoutSession session) => 'employee-${session.employeeId}';

  Map? _stored(CheckoutSession session) {
    final data = _storage.read(_key(session));
    if (data is! Map || data['attendance_id'] != session.attendanceId) {
      return null;
    }
    return data;
  }

  AutomaticCheckoutStatus? status(CheckoutSession session) {
    final value = _stored(session)?['status'];
    return AutomaticCheckoutStatus.values
        .where((status) => status.name == value)
        .firstOrNull;
  }

  DateTime? exitDeadline(CheckoutSession session) {
    final firstOutside = _firstOutside;
    if (_observedSession != session || firstOutside == null) return null;
    return firstOutside.add(gracePeriod);
  }

  DateTime? recordedExit(CheckoutSession session) {
    final stored = _stored(session);
    if (stored == null) return null;
    return DateTime.tryParse(stored['checkout_at'].toString());
  }

  bool wasRecordedAutomatically(CheckoutSession session) =>
      _stored(session)?['sync_result'] == CheckoutSyncResult.accepted.name;

  void resetExit() {
    _firstOutside = null;
    _lastSample = null;
  }

  bool shouldRemind({
    required CheckoutSession session,
    required DateTime checkedInAt,
    required OfficeLocationStatus location,
    required DateTime sampledAt,
  }) {
    if (location == OfficeLocationStatus.inside) {
      if (_remindedSession == session) _remindedSession = null;
      return false;
    }
    if (location != OfficeLocationStatus.outside ||
        _remindedSession == session) {
      return false;
    }
    final officeLocalTime = officeTime(sampledAt);
    if (sampledAt.isBefore(checkedInAt) ||
        !sampledAt.isBefore(checkedInAt.add(requiredHours)) ||
        (officeLocalTime.hour == 13 && officeLocalTime.minute < 30)) {
      return false;
    }
    _remindedSession = session;
    return true;
  }

  Future<bool> observe({
    required CheckoutSession session,
    required DateTime checkedInAt,
    required OfficeLocationStatus location,
    required DateTime sampledAt,
    OfficeBoundaryEvent? boundaryEvent,
  }) async {
    if (_observedSession != session || _observedCheckIn != checkedInAt) {
      resetExit();
      _observedSession = session;
      _observedCheckIn = checkedInAt;
      _lastInside = null;
    }

    if (sampledAt.isBefore(checkedInAt.add(requiredHours))) {
      resetExit();
      return false;
    }
    if (_lastSample?.isBefore(sampledAt) == false) return false;
    _lastSample = sampledAt;
    if (location == OfficeLocationStatus.inside) {
      _lastInside = sampledAt;
      _firstOutside = null;
      return false;
    }
    final boundaryTime = boundaryEvent?.observedAt;
    if (boundaryTime != null &&
        !boundaryTime.isAfter(sampledAt) &&
        boundaryEvent?.outside == false &&
        _firstOutside?.isBefore(boundaryTime) == true) {
      _firstOutside = null;
    }
    if (location != OfficeLocationStatus.outside || _busy) return false;
    final canUseBackgroundExit =
        boundaryTime != null &&
        boundaryEvent?.outside == true &&
        !boundaryTime.isBefore(checkedInAt.add(requiredHours)) &&
        (_lastInside?.isBefore(boundaryTime) ?? true) &&
        !boundaryTime.isAfter(sampledAt);
    _firstOutside ??= canUseBackgroundExit ? boundaryTime : sampledAt;
    if (sampledAt.difference(_firstOutside!) < gracePeriod) return false;

    final exitedAt = _firstOutside!;
    _busy = true;
    try {
      await ready;
      if (_observedSession != session || _firstOutside != exitedAt) {
        return false;
      }
      final previous = _storage.read(_key(session));
      if (previous is Map &&
          (previous['status'] == AutomaticCheckoutStatus.pending.name ||
              previous['attendance_id'] == session.attendanceId)) {
        return false;
      }
      final event = AutomaticCheckoutEvent(
        session: session,
        exitedAt: exitedAt,
        confirmedAt: sampledAt,
      );
      await _save(event, AutomaticCheckoutStatus.pending);
      resetExit();
      return true;
    } finally {
      _busy = false;
    }
  }

  Future<AutomaticCheckoutStatus?> sync(int employeeId) async {
    if (_busy) return null;
    _busy = true;
    try {
      await ready;
      final data = _storage.read('employee-$employeeId');
      if (data is! Map ||
          data['status'] != AutomaticCheckoutStatus.pending.name) {
        return null;
      }
      final attendanceId = data['attendance_id'];
      final exit = DateTime.tryParse(data['checkout_at'].toString());
      if (attendanceId is! int || exit == null) return null;
      final confirmedAt =
          DateTime.tryParse(data['confirmed_at'].toString()) ??
          exit.add(gracePeriod);
      final event = AutomaticCheckoutEvent(
        session: (employeeId: employeeId, attendanceId: attendanceId),
        exitedAt: exit,
        confirmedAt: confirmedAt,
      );
      final result = await submit(event);
      final status = result == CheckoutSyncResult.rejected
          ? AutomaticCheckoutStatus.rejected
          : AutomaticCheckoutStatus.confirmed;
      await _save(event, status, result: result);
      return status;
    } on Exception {
      return null;
    } finally {
      _busy = false;
    }
  }

  Future<void> _save(
    AutomaticCheckoutEvent event,
    AutomaticCheckoutStatus status, {
    CheckoutSyncResult? result,
  }) => _storage.write(_key(event.session), {
    ...event.toJson(),
    'status': status.name,
    if (result != null) 'sync_result': result.name,
  });
}
