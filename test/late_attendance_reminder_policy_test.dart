import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/modules/attendance/data/models/attendance_list.dart';
import 'package:hrms_ys/app/modules/attendance/services/attendance_reminder_inbox.dart';
import 'package:hrms_ys/app/modules/attendance/services/late_attendance_reminder_policy.dart';

void main() {
  final today = DateTime.utc(2026, 12, 17);

  AttendanceData row(int id, {Object? flag = 1, String status = 'Present'}) =>
      AttendanceData.fromJson({
        'id': id,
        'is_late': flag,
        'att_status': status,
      });

  AttendanceReminderEntry? reminder(Map<DateTime, AttendanceData> records) =>
      LateAttendanceReminderPolicy.latest(
        employee: 42,
        today: today,
        now: today,
        records: records,
      );

  test('three late marks are allowed and LOP applies from the fourth', () {
    final records = <DateTime, AttendanceData>{};
    final messages = [
      '2 late marks left',
      '1 late mark left',
      'Your next late mark triggers loss of pay (LOP)',
      'Company policy applies loss of pay (LOP) from the 4th late mark',
    ];

    for (var count = 1; count <= messages.length; count++) {
      final date = DateTime.utc(2026, 12, count);
      records[date] = row(count, flag: '1');
      final entry = reminder(records)!;
      expect(entry.body, contains(messages[count - 1]));
      expect(entry.date, date);
      expect(entry.attendanceId, count);
      expect(entry.payload['reminder_type'], 'late');
      expect(entry.payload['day'], count);
      expect(
        entry.key,
        isNot(
          AttendanceReminderEntry.keyFor(
            42,
            AttendanceReminderType.missed,
            date,
          ),
        ),
      );
    }
    expect(reminder(records)!.body, contains('regardless of leave balance'));
  });

  test(
    'uses confirmed late dates in the current month and respects corrections',
    () {
      final records = {
        DateTime.utc(2026, 11, 30): row(30),
        DateTime.utc(2026, 12, 1): row(1, flag: 0, status: 'Late'),
        DateTime.utc(2026, 12, 2): row(2, status: 'Leave'),
        DateTime.utc(2026, 12, 3): row(3, flag: null, status: 'Late'),
        DateTime.utc(2026, 12, 18): row(18),
      };
      final entry = reminder(records)!;
      expect(entry.attendanceId, 3);
      expect(entry.body, contains('1 in December'));

      records[DateTime.utc(2026, 12, 3)] = row(3, flag: 0);
      expect(reminder(records), isNull);
    },
  );
}
