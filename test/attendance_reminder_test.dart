import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/modules/attendance/data/models/attendance_list.dart';
import 'package:hrms_ys/app/modules/attendance/services/attendance_reminder_service.dart';

AttendanceData record(
  String status, {
  int? applied = 0,
  String? holiday,
  String? checkout = '18:00:00',
}) => AttendanceData.fromJson({
  'att_status': status,
  'isApplied': applied,
  'holiday': holiday,
  'in_time': '09:00:00',
  'out_time': checkout,
});

void main() {
  test('reminds for explicit absence and incomplete time records', () {
    expect(AttendanceReminderService.needsAction(record('Absent')), isTrue);
    expect(
      AttendanceReminderService.needsAction(
        record('Present', checkout: '00:00:00'),
      ),
      isTrue,
    );
    expect(AttendanceReminderService.needsAction(record('Present')), isFalse);
  });

  test('skips holidays, weekly offs, leave, and existing requests', () {
    for (final row in [
      record('Holiday', checkout: null),
      record('Weekly Off', checkout: null),
      record('Leave', checkout: null),
      record('Absent', holiday: 'Company holiday'),
      record('Absent', applied: 1),
      record('Absent', applied: null),
    ]) {
      expect(AttendanceReminderService.needsAction(row), isFalse);
    }
  });
}
