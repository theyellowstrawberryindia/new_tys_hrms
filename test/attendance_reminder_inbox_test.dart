import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hrms_ys/app/core/configs/app_configs.dart';
import 'package:hrms_ys/app/core/utils/app_storage.dart';
import 'package:hrms_ys/app/data/models/current_user.dart';
import 'package:hrms_ys/app/modules/attendance/controllers/attendance_controller.dart';
import 'package:hrms_ys/app/modules/attendance/data/models/attendance_list.dart';
import 'package:hrms_ys/app/modules/attendance/services/attendance_reminder_inbox.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'read reminders persist across sign-out and cleared ones stay cleared',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'reminder-inbox-',
      );
      const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
      binding.defaultBinaryMessenger.setMockMethodCallHandler(pathProvider, (
        call,
      ) async {
        expect(call.method, 'getApplicationDocumentsDirectory');
        return directory.path;
      });
      addTearDown(() {
        binding.defaultBinaryMessenger.setMockMethodCallHandler(
          pathProvider,
          null,
        );
      });
      final appStorage = GetStorage(AppConfig.appStorageName, directory.path);
      final reminderStorage = GetStorage(
        'attendance_reminder_inbox',
        directory.path,
      );
      await appStorage.initStorage;
      final inbox = AttendanceReminderInbox.instance;
      await inbox.initialize();
      addTearDown(() async {
        await appStorage.erase();
        await reminderStorage.erase();
      });

      Future<void> signIn(int employee) async {
        await AppStorage.instance.setUserData(
          CurrentUser.fromJson({
            'data': [
              {'userid': employee, 'status': 0},
            ],
          }),
        );
        AppStorage.setIsLoggedIn(true);
      }

      await signIn(42);
      final daily = AttendanceReminderEntry(
        employee: 42,
        type: AttendanceReminderType.missed,
        date: DateTime.utc(2026, 12, 16),
        body: 'Please regularise your attendance.',
        availableAt: DateTime.now().subtract(const Duration(minutes: 1)),
        attendanceId: 712,
      );
      final month = AttendanceReminderEntry(
        employee: 42,
        type: AttendanceReminderType.monthEnd,
        date: DateTime.utc(2026, 12),
        body: 'Review your attendance.',
        availableAt: DateTime.now().add(const Duration(hours: 1)),
      );

      await inbox.save(daily);
      await inbox.save(month);
      expect(inbox.visible.single.payload['attendance_id'], 712);
      expect(inbox.visible.single.isRead, isFalse);
      expect(month.payload, isNot(contains('day')));
      await inbox.removeIfScheduled(42, month.key);
      final scheduled = reminderStorage.read<Map>('employee_42');
      expect(scheduled?.containsKey(month.key), isFalse);

      expect(await inbox.markRead(42, daily.key), isTrue);
      expect(inbox.visible.single.isRead, isTrue);

      AppStorage.setIsLoggedIn(false);
      expect(inbox.visible, isEmpty);
      await signIn(99);
      expect(inbox.visible, isEmpty);
      expect(await inbox.clear(42, daily.key), isFalse);
      await signIn(42);
      expect(inbox.visible.single.isRead, isTrue);

      expect(await inbox.clear(42, daily.key), isTrue);
      await inbox.save(daily);
      expect(inbox.visible, isEmpty);
      expect(inbox.isHandled(daily), isTrue);
    },
  );

  test('Attendance selects an exact ID before falling back to the date', () {
    final first = AttendanceData.fromJson({
      'id': 321,
      'att_date': '2026-12-16',
    });
    final second = AttendanceData.fromJson({
      'id': '712',
      'att_date': '2026-12-16',
    });
    final other = AttendanceData.fromJson({'id': 90, 'att_date': '2026-12-17'});
    final month = [first, second, other];
    expect(
      AttendanceController.recordsForReminder(
        month,
        attendanceId: 712,
        day: 16,
      ),
      [second],
    );
    expect(
      AttendanceController.recordsForReminder(
        month,
        attendanceId: 999,
        day: 16,
      ),
      [first, second],
    );
    expect(AttendanceController.recordsForReminder(month), month);
  });
}
