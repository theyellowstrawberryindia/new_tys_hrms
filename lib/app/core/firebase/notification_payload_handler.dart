/*
 *  Created by Yellow Strawberry LLP on 23/06/26, 3:24 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 23/06/26, 3:24 pm
 *
 */

import 'dart:async';

import '../../modules/attendance/services/attendance_reminder_service.dart';
import '../../modules/attendance/services/attendance_reminder_inbox.dart';
import '../constants/notification_label.dart';
import '../services/notification_service.dart';
import '../utils/app_storage.dart';
import '../../modules/dashboard/controllers/dashboard_controller.dart';
import '../../modules/updates/controllers/update_controller.dart';
import '../../shared/packages.dart';

class NotificationPayloadHandler {
  NotificationPayloadHandler._();

  static final instance = NotificationPayloadHandler._();

  bool isForeground = true;
  Map<String, dynamic>? _pendingAttendanceReminder;

  void handle(Map<String, dynamic> payload) {
    unawaited(NotificationService.service.refreshDeliveredBadge());
    if (payload['label'] == AttendanceReminderService.label) {
      if (!AppStorage.isLoggedIn()) return;
      _pendingAttendanceReminder = payload;
      openPendingAttendanceReminder();
      return;
    }

    debugPrint("FCM DATA => $payload");

    if (!AppStorage.isLoggedIn() || !Get.isRegistered<DashboardController>()) {
      AppStorage.instance.setValue("pending_notification", payload);

      return;
    }

    _navigate(payload);
  }

  void openPendingAttendanceReminder() {
    final payload = _pendingAttendanceReminder;
    if (payload == null || !Get.isRegistered<DashboardController>()) return;
    _pendingAttendanceReminder = null;
    final employee = AppStorage.instance.getUserData().data.firstOrNull?.userid;
    if (!AppStorage.isLoggedIn() || payload['employee'] != employee) return;
    final year = payload['year'];
    final month = payload['month'];
    final day = payload['day'];
    if (year is! int || month is! int || month < 1 || month > 12) return;
    if (employee == null) return;
    final date = DateTime.utc(year, month, day is int ? day : 1);
    final type = switch (payload['reminder_type']) {
      'late' when day is int => AttendanceReminderType.late,
      _ when day is int => AttendanceReminderType.missed,
      _ => AttendanceReminderType.monthEnd,
    };
    final key = AttendanceReminderEntry.keyFor(employee, type, date);
    unawaited(_readReminder(employee, key));
    Get.until((route) => route.isFirst);
    Get.find<DashboardController>().openAttendanceReminder(
      DateTime(year, month),
      day: day is int ? day : null,
      attendanceId: int.tryParse(payload['attendance_id']?.toString() ?? ''),
    );
  }

  Future<void> _readReminder(int employee, String key) async {
    try {
      await AttendanceReminderInbox.instance.markRead(employee, key);
      await AttendanceReminderService.instance.dismissSystemNotification(key);
    } catch (error) {
      debugPrint('Attendance reminder read update failed: ${error.runtimeType}');
    }
  }

  void _navigate(Map<String, dynamic> payload) {
    final label = payload['label']?.toString() ?? "";

    Get.until((route) => route.isFirst);

    final token = AppStorage.getUserToken();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!AppStorage.isLoggedIn() ||
          AppStorage.getUserToken() != token ||
          !Get.isRegistered<DashboardController>()) {
        return;
      }
      final dashboard = Get.find<DashboardController>();

      switch (label) {
        /// Leave
        case NotificationLabel.leave:
          dashboard.changeTab(2);

          if (Get.isRegistered<UpdateController>()) {
            final controller = Get.find<UpdateController>();
            controller.refreshUpdates();
            controller.changeTab(0);
          }
          break;

        /// Regularization
        case NotificationLabel.regularization:
          dashboard.changeTab(2);

          if (Get.isRegistered<UpdateController>()) {
            final controller = Get.find<UpdateController>();
            controller.refreshUpdates();
            controller.changeTab(0);

          }
          break;

        /// Reimbursement
        case NotificationLabel.reimbursement:
          dashboard.changeTab(2);

          if (Get.isRegistered<UpdateController>()) {
            final controller = Get.find<UpdateController>();
            controller.refreshUpdates();
            controller.changeTab(0);
          }
          break;

        /// Birthday
        case NotificationLabel.birthday:
          dashboard.changeTab(2);

          if (Get.isRegistered<UpdateController>()) {
            final controller = Get.find<UpdateController>();
            controller.refreshUpdates();
            controller.changeTab(2);
          }
          break;

        /// General Notification
        case NotificationLabel.general:
          dashboard.changeTab(0);

          if (Get.isRegistered<UpdateController>()) {
            final controller = Get.find<UpdateController>();
            controller.refreshUpdates();
            controller.changeTab(2);
          }
          break;

        default:
          dashboard.changeTab(2);

          if (Get.isRegistered<UpdateController>()) {
            final controller = Get.find<UpdateController>();
            controller.refreshUpdates();
            controller.changeTab(2);
          }
      }

      debugPrint("Notification Navigation => Label: $label");
    });
  }
}
