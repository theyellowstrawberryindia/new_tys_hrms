import 'dart:async';

/*
 *  Created by Yellow Strawberry LLP on 23/05/26, 1:00 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 23/05/26, 1:00 pm
 *
 */
import 'package:hrms_ys/app/modules/home/controllers/home_controller.dart';
import 'package:hrms_ys/app/modules/profile/controllers/profile_controller.dart';
import 'package:hrms_ys/app/modules/updates/controllers/update_controller.dart';

import '../../../core/firebase/notification_payload_handler.dart';
import '../../../core/services/notification_service.dart';
import '../../attendance/services/attendance_reminder_service.dart';
import '../../../core/services/app_update_service.dart';
import '../../../core/utils/app_storage.dart';
import '../../../shared/packages.dart';
import '../../attendance/views/attendance_screen.dart';
import '../../home/views/home_screen.dart';
import '../../profile/views/profile_screen.dart';
import '../../updates/views/update_screen.dart';
import '../../attendance/bindings/attendance_binding.dart';
import '../../home/bindings/home_binding.dart';
import '../../profile/bindings/profile_binding.dart';
import '../../updates/bindings/update_binding.dart';
import '../../attendance/controllers/attendance_controller.dart';

/// For your HRMS project,
/// (controllers registered once, APIs loaded on demand with a _loaded flag
/// and explicit loadData() methods) is the architecture
/// It fits well with GetX, 'preserves your existing navigation logic,
/// and avoids the complexity of creating and destroying controllers dynamically.

class DashboardController extends GetxController
    with GetTickerProviderStateMixin {
  DashboardController({AppUpdateService? appUpdates})
    : _appUpdates = appUpdates ?? AppUpdateService();

  final AppUpdateService _appUpdates;
  AvailableAppUpdate? _availableUpdate;
  String? get availableUpdateVersion => _availableUpdate?.versionLabel;

  bool get showUpdateRibbon {
    final available = _availableUpdate?.key;
    return available != null &&
        AppStorage.instance.valueFor(StorageKey.dismissedAppUpdate) !=
            available;
  }

  @override
  void onReady() {
    super.onReady();
    unawaited(_checkForUpdate());
    NotificationPayloadHandler.instance.openPendingAttendanceReminder();
    unawaited(AttendanceReminderService.instance.refresh());
    if (AppStorage.isLoggedIn()) {
      unawaited(NotificationService.service.refreshDeliveredBadge());
      unawaited(Get.find<UpdateController>().getNotifications());
    }
  }

  Future<void> _checkForUpdate() async {
    final updateVersion = await _appUpdates.availableUpdate();
    if (isClosed || updateVersion == null) return;
    _availableUpdate = updateVersion;
    update();
  }

  void dismissUpdateRibbon() {
    AppStorage.instance.setValue(
      StorageKey.dismissedAppUpdate,
      _availableUpdate?.key,
    );
    update();
  }

  Future<void> openAppStore() async {
    if (!await _appUpdates.openStore() && !isClosed) {
      Toast.error(message: "Couldn’t open the app store. Try again.");
    }
  }

  int selectedIndex = 0;

  late final AnimationController navAnimationController;
  double selectedIconSlideOffset = 0;

  final List<Widget> screens = [
    const HomeScreen(),

    const AttendanceScreen(),

    const UpdateScreen(),

    const ProfileScreen(),
  ];

  Future<void> changeTab(int index) => _changeTab(index);

  Future<void> openAttendanceReminder(
    DateTime period, {
    int? day,
    int? attendanceId,
  }) => _changeTab(
    1,
    attendancePeriod: period,
    attendanceDay: day,
    attendanceId: attendanceId,
  );

  Future<void> _changeTab(
    int index, {
    DateTime? attendancePeriod,
    int? attendanceDay,
    int? attendanceId,
  }) async {
    if (selectedIndex == index && attendancePeriod == null) return;

    if (selectedIndex != index) {
      selectedIconSlideOffset = index > selectedIndex ? -.20 : .20;
      selectedIndex = index;
      navAnimationController.forward(from: 0);
      update();
    }

    switch (index) {
      case 0:
        Get.find<HomeController>().loadData();
        break;

      case 1:
        await Get.find<AttendanceController>().refreshAttendance(
          period: attendancePeriod,
          day: attendanceDay,
          attendanceId: attendanceId,
        );
        break;

      case 2:
        Get.find<UpdateController>().loadData();
        break;

      case 3:
        Get.find<ProfileController>().loadData();
        break;
    }
  }

  @override
  void onInit() {
    HomeBinding().dependencies();

    AttendanceBinding().dependencies();

    UpdateBinding().dependencies();

    ProfileBinding().dependencies();

    super.onInit();

    _initBottomAnimation();
  }

  void _initBottomAnimation() {
    navAnimationController = AnimationController(
      vsync: this,
      value: 1,
      duration: const Duration(milliseconds: 340),
    );
  }

  @override
  void onClose() {
    navAnimationController.dispose();

    super.onClose();
  }
}
