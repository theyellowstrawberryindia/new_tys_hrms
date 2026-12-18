import 'package:intl/intl.dart';

import '../data/models/attendance_list.dart';
import 'attendance_reminder_inbox.dart';

class LateAttendanceReminderPolicy {
  static const allowedLateMarks = 3;

  static AttendanceReminderEntry? latest({
    required int employee,
    required DateTime today,
    required DateTime now,
    required Map<DateTime, AttendanceData> records,
  }) {
    final lateDates = records.entries.where((entry) {
      final date = entry.key;
      if (date.year != today.year ||
          date.month != today.month ||
          date.day > today.day) {
        return false;
      }

      final row = entry.value;
      final status = row.attStatus?.trim().toLowerCase();
      if (const {'absent', 'holiday', 'weekly off', 'leave'}.contains(status)) {
        return false;
      }
      return row.isLate == null ? status == 'late' : row.isLate == 1;
    }).toList()..sort((left, right) => left.key.compareTo(right.key));
    if (lateDates.isEmpty) return null;

    final latest = lateDates.last;
    final count = lateDates.length;
    final remaining = allowedLateMarks - count;
    final month = DateFormat('MMMM').format(latest.key);
    final date = DateFormat('d MMM').format(latest.key);
    final status = switch (remaining) {
      2 => 'You have 2 late marks left before loss of pay (LOP) applies.',
      1 => 'You have 1 late mark left before loss of pay (LOP) applies.',
      0 => 'Your next late mark triggers loss of pay (LOP), regardless of leave balance.',
      _ => 'Company policy applies loss of pay (LOP) from the 4th late mark, regardless of leave balance.',
    };
    return AttendanceReminderEntry(
      employee: employee,
      type: AttendanceReminderType.late,
      date: latest.key,
      body: 'Late mark on $date. $count in $month. $status',
      availableAt: now,
      attendanceId: latest.value.id,
    );
  }
}
