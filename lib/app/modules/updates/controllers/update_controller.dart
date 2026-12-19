/*
 *  Created by Yellow Strawberry LLP on 25/05/26, 2:37 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 25/05/26, 2:37 pm
 *
 */

import '../../../core/utils/utils.dart';
import '../../../shared/packages.dart';
import '../views/approval_detail_screen.dart';
import '../data/models/holiday_model.dart';
import '../data/models/update_item_model.dart';
import '../data/repositories/update_repository.dart';

class UpdateController extends GetxController {
  final updateRepository = UpdateRepository();

  int selectedTab = 0;

  List<HolidayData> holidayList = [];

  List<UpdateItem> approvalList = [];

  List<UpdateItem> notificationList = [];

  Future<void>? _notificationRequest;

  final PageController pageController = PageController();

  bool _loaded = false;


  void changeTab(int index) {
    selectedTab = index;

    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );

    update();
  }

  void onPageChanged(int index) {
    selectedTab = index;
    update();
  }




  Future<void> loadData() async {
    if (_loaded) {
      await getNotifications();
      return;
    }

    _loaded = true;

    getApprovals();

    getNotifications();

    getHolidays();
  }

  Future<void> refreshUpdates() async {
    try {
      approvalList.clear();
      holidayList.clear();

      update();

      await Future.wait([
        getApprovals(),
        getHolidays(),
        getNotifications(),
      ]);
    } catch (e) {
      AppUtils.printMessage("Refresh Error => $e");
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "approved":
        return AppColor.kSuccessColor;

      case "rejected":
        return AppColor.kErrorColor;

      default:
        return AppColor.kPrimaryColor;
    }
  }

  void openNotificationDetail(UpdateItem item) {
    Get.to(
          () => ApprovalDetailScreen(
        item: item,
      ),
    );
  }

  Future<void> getApprovals() async {
    Loader.showLoader();

    updateRepository.getApprovals().then(
      (value) {
        Loader.hideLoader();

        approvalList = (value['data'] as List)
            .map((e) => UpdateItem.fromJson(e))
            .toList();

        update();
      },
      onError: (e) {
        Loader.hideLoader();

        Toast.error(message: e);
      },
    );
  }

  Future<void> getNotifications() =>
      _notificationRequest ??= _fetchNotifications().whenComplete(() {
        _notificationRequest = null;
      });

  Future<void> _fetchNotifications() async {
    try {
      final response = await updateRepository.getNotifications();
      if (isClosed || response['success'] == false) return;
      final records = response['data'];
      if (records is! List) return;

      notificationList = records
          .whereType<Map<String, dynamic>>()
          .map(UpdateItem.fromJson)
          .toList();
      update();
    } catch (error) {
      debugPrint('Notification refresh failed: ${error.runtimeType}');
    }
  }

  Future<void> getHolidays() async {
    Loader.showLoader();

    updateRepository.getHolidays().then(
          (value) {
        Loader.hideLoader();

        holidayList = (value['data'] as List)
            .map((e) => HolidayData.fromJson(e))
            .toList();

        update();
      },
      onError: (e) {
        Loader.hideLoader();

        Toast.error(message: e);
      },
    );
  }
}
