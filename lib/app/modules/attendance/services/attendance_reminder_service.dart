import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/services/notification_service.dart';
import '../../../core/utils/app_storage.dart';
import '../../leave/services/leave_eligibility.dart';
import 'attendance_reminder_inbox.dart';
import 'late_attendance_reminder_policy.dart';
import '../data/models/attendance_list.dart';
import '../data/repositories/attendance_repository.dart';

class AttendanceReminderService {
  AttendanceReminderService._();

  static final instance = AttendanceReminderService._();
  static const label = AttendanceReminderEntry.notificationLabel;
  static const _dailyId = 41001;
  static const _monthEndId = 41002;
  static const _lateId = 41003;
  static const _dailyKey = 'attendance_daily_reminder';
  static const _monthEndKey = 'attendance_month_end_reminder';
  static const _lateKey = 'attendance_late_reminder';
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'attendance_reminders',
      'Attendance reminders',
      channelDescription: 'Missed attendance and month-end reminders',
      visibility: NotificationVisibility.private,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final _inbox = AttendanceReminderInbox.instance;
  final _repository = AttendanceRepository();
  final _storage = AppStorage.instance;
  final _plugin = NotificationService.service.flutterLocalNotificationsPlugin;
  late final tz.Location _officeZone;
  Future<void> _cleanup = Future.value();
  String? _refreshingToken;

  void initialize() {
    tz_data.initializeTimeZones();
    _officeZone = tz.getLocation('Asia/Kolkata');
    _storage.listenForSignOut(_cancelReminders);
    if (!AppStorage.isLoggedIn()) _cancelReminders();
  }

  void _cancelReminders() {
    _cleanup = _cleanup.then((_) async {
      try {
        await _plugin.cancel(id: _dailyId);
        await _plugin.cancel(id: _monthEndId);
        await _plugin.cancel(id: _lateId);
      } catch (error) {
        debugPrint('Attendance reminder cleanup failed: ${error.runtimeType}');
      }
    });
  }

  Future<void> refresh() async {
    _inbox.refresh();
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final token = AppStorage.getUserToken();
    if (!AppStorage.isLoggedIn() ||
        token.isEmpty ||
        token == _refreshingToken) {
      return;
    }
    _refreshingToken = token;
    try {
      await _cleanup;
      if (!_isCurrent(token)) return;
      final canNotify = await _notificationsEnabled();
      if (!_isCurrent(token)) return;
      final user = _storage.getUserData();
      final employee = user.data.firstOrNull?.userid ?? 0;
      if (employee <= 0) return;

      final now = tz.TZDateTime.now(_officeZone);
      final today = DateTime.utc(now.year, now.month, now.day);
      final rows = await _fetchMonth(today);
      if (!_isCurrent(token)) return;

      final lateReminder = LateAttendanceReminderPolicy.latest(
        employee: employee,
        today: today,
        now: now,
        records: rows,
      );
      if (lateReminder != null) {
        try {
          await _publishReminder(
            lateReminder,
            token: token,
            canNotify: canNotify,
            storageKey: _lateKey,
            notificationId: _lateId,
          );
        } catch (error) {
          debugPrint('Late attendance reminder failed: ${error.runtimeType}');
        }
      }
      if (!_isCurrent(token)) return;

      final canApply = LeaveEligibility.canApply(user, now: today);
      final action = canApply
          ? 'Regularise attendance or apply for leave if you have balance.'
          : 'Please regularise your attendance.';
      final monthEnd = tz.TZDateTime(
        _officeZone,
        today.year,
        today.month + 1,
        0,
        18,
      );
      final unresolved = rows.entries
          .where(
            (entry) => entry.key.isBefore(today) && needsAction(entry.value),
          )
          .length;

      await _updateMonthEnd(
        employee: employee,
        token: token,
        canNotify: canNotify,
        monthEnd: monthEnd,
        unresolved: unresolved,
        action: action,
      );
      if (!_isCurrent(token)) return;

      // Check the previous working day, crossing the month boundary if needed.
      var day = today.subtract(const Duration(days: 1));
      Map<DateTime, AttendanceData>? previousMonth;
      AttendanceData? previous;
      for (var offset = 0; offset < 7; offset++) {
        if (day.month == today.month) {
          previous = rows[day];
        } else {
          previousMonth ??= await _fetchMonth(day);
          previous = previousMonth[day];
        }
        if (previous == null || !_isDayOff(previous)) break;
        previous = null;
        day = day.subtract(const Duration(days: 1));
      }
      if (!_isCurrent(token)) return;

      final summaryCoversDay =
          today.day == monthEnd.day &&
          day.month == today.month &&
          unresolved > 0;
      if (previous == null || !needsAction(previous) || summaryCoversDay) {
        return;
      }
      final reminder = AttendanceReminderEntry(
        employee: employee,
        type: AttendanceReminderType.missed,
        date: day,
        attendanceId: previous.id,
        body:
            'Attendance needs attention for ${DateFormat('d MMM').format(day)}. $action',
        availableAt: now,
      );
      await _publishReminder(
        reminder,
        token: token,
        canNotify: canNotify,
        storageKey: _dailyKey,
        notificationId: _dailyId,
      );
    } catch (error) {
      debugPrint('Attendance reminder refresh failed: ${error.runtimeType}');
    } finally {
      if (_refreshingToken == token) _refreshingToken = null;
    }
  }

  Future<void> _publishReminder(
    AttendanceReminderEntry reminder, {
    required String token,
    required bool canNotify,
    required String storageKey,
    required int notificationId,
  }) async {
    final previous = _storage.valueFor(storageKey);
    if (reminder.type == AttendanceReminderType.late &&
        previous is String &&
        reminder.key.compareTo(previous) < 0) {
      return;
    }
    await _inbox.save(reminder);
    if (!_isCurrent(token) ||
        !canNotify ||
        previous == reminder.key ||
        _inbox.isHandled(reminder)) {
      return;
    }

    _storage.setValue(storageKey, reminder.key);
    try {
      await _plugin.show(
        id: notificationId,
        title: reminder.title,
        body: reminder.body,
        notificationDetails: _details,
        payload: jsonEncode(reminder.payload),
      );
    } catch (_) {
      if (_isCurrent(token)) {
        if (previous == null) {
          _storage.remove(storageKey);
        } else {
          _storage.setValue(storageKey, previous);
        }
      }
      rethrow;
    }
    NotificationService.service.markDelivered(token);
  }

  Future<void> _updateMonthEnd({
    required int employee,
    required String token,
    required bool canNotify,
    required tz.TZDateTime monthEnd,
    required int unresolved,
    required String action,
  }) async {
    final now = tz.TZDateTime.now(_officeZone);
    final reminder = AttendanceReminderEntry(
      employee: employee,
      type: AttendanceReminderType.monthEnd,
      date: DateTime.utc(monthEnd.year, monthEnd.month),
      body: unresolved == 1
          ? 'You have 1 attendance day to resolve. $action'
          : 'You have $unresolved attendance days to resolve. $action',
      availableAt: monthEnd,
    );
    if (unresolved == 0) {
      if (now.isBefore(monthEnd)) {
        await _inbox.removeIfScheduled(employee, reminder.key);
        if (!_isCurrent(token)) return;
        _storage.remove(_monthEndKey);
        await _plugin.cancel(id: _monthEndId);
      }
      return;
    }

    if (now.year != monthEnd.year || now.month != monthEnd.month) return;
    await _inbox.save(reminder);
    if (!_isCurrent(token) || !canNotify || _inbox.isHandled(reminder)) return;
    final payload = jsonEncode(reminder.payload);
    if (now.isBefore(monthEnd)) {
      await _plugin.zonedSchedule(
        id: _monthEndId,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: monthEnd,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    } else {
      if (now.day != monthEnd.day ||
          _storage.valueFor(_monthEndKey) == reminder.key) {
        return;
      }
      await _plugin.show(
        id: _monthEndId,
        title: reminder.title,
        body: reminder.body,
        notificationDetails: _details,
        payload: payload,
      );
      NotificationService.service.markDelivered(token);
    }
    if (_isCurrent(token)) _storage.setValue(_monthEndKey, reminder.key);
  }

  Future<void> dismissSystemNotification(String key) async {
    try {
      if (_storage.valueFor(_dailyKey) == key) {
        await _plugin.cancel(id: _dailyId);
      } else if (_storage.valueFor(_lateKey) == key) {
        await _plugin.cancel(id: _lateId);
      } else if (_storage.valueFor(_monthEndKey) == key) {
        await _plugin.cancel(id: _monthEndId);
      }
      await NotificationService.service.refreshDeliveredBadge();
    } catch (error) {
      debugPrint('Attendance reminder dismissal failed: ${error.runtimeType}');
    }
  }

  Future<Map<DateTime, AttendanceData>> _fetchMonth(DateTime date) async {
    final raw = await _repository
        .getAttendance({
          'year': date.year,
          'month': DateFormat('MMMM', 'en').format(date),
        })
        .timeout(const Duration(seconds: 15));
    final response = AttendanceListResponse.fromJson(
      raw as Map<String, dynamic>,
    );
    if (response.success != true || raw['data'] is! List) {
      throw StateError('Attendance data unavailable');
    }
    final records = <DateTime, AttendanceData>{};
    for (final row in response.data) {
      final dateValue = DateTime.tryParse(row.attDate ?? '');
      if (dateValue == null ||
          dateValue.year != date.year ||
          dateValue.month != date.month) {
        continue;
      }
      final day = DateTime.utc(dateValue.year, dateValue.month, dateValue.day);
      // When multiple rows exist, retain a resolved row over an unresolved one.
      if (!records.containsKey(day) || !needsAction(row)) records[day] = row;
    }
    return records;
  }

  static bool _isDayOff(AttendanceData row) {
    final status = row.attStatus?.trim().toLowerCase();
    return status == 'holiday' || status == 'weekly off';
  }

  @visibleForTesting
  static bool needsAction(AttendanceData row) {
    if (row.isApplied != 0 || _isDayOff(row)) return false;
    final holiday = row.holiday?.trim();
    if (holiday != null && holiday.isNotEmpty && holiday != '0') return false;
    final status = row.attStatus?.trim().toLowerCase();
    return status == 'absent' ||
        status == 'incomplete' ||
        ((status == 'present' || status == 'late') &&
            (_missingTime(row.inTime) || _missingTime(row.outTime)));
  }

  static bool _missingTime(String? time) =>
      time == null ||
      const ['', '-', '00:00', '00:00:00'].contains(time.trim());

  static bool _isCurrent(String token) =>
      AppStorage.isLoggedIn() && AppStorage.getUserToken() == token;

  Future<bool> _notificationsEnabled() async {
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    final options = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.checkPermissions();
    return options?.isEnabled == true || options?.isProvisionalEnabled == true;
  }
}
