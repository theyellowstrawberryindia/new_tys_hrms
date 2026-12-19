/*
 *  Created by Yellow Strawberry LLP on 25/05/26, 2:30 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 25/05/26, 2:30 pm
 *
 */

import 'package:hrms_ys/app/shared/widgets/common_svg_icon.dart';

import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_surface.dart';

import '../../attendance/services/office_geofence.dart';
import '../controllers/home_controller.dart';
import '../widgets/attendance_help.dart';
import '../widgets/attendance_location_card.dart';
import '../widgets/biometric_attendance_banner.dart';
import '../widgets/home_attendance_card.dart';
import '../widgets/home_glass_header.dart';
import '../../dashboard/controllers/dashboard_controller.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) {
        final theme = Theme.of(context);
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-.35, -.1),
                radius: 1,
                colors: [
                  Color.alphaBlend(
                    theme.colorScheme.primary.withValues(
                      alpha:
                          (theme.brightness == Brightness.dark ? .045 : .055) *
                          AppTheme.yellowBackgroundOpacityScale,
                    ),
                    theme.scaffoldBackgroundColor,
                  ),
                  theme.scaffoldBackgroundColor,
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: RefreshIndicator(
                color: AppColor.kPrimaryColor,

                backgroundColor: Theme.of(context).scaffoldBackgroundColor,

                onRefresh: controller.refreshHome,

                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),

                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      25,
                      20,
                      25,
                      20 + MediaQuery.paddingOf(context).bottom,
                    ),

                    child: Column(
                      children: [
                        AttendanceHelp(
                          automaticCheckoutAvailable:
                              controller.automaticCheckoutAvailable,
                          checkedInEmployeeId:
                              controller.isOfficeEmployee &&
                                  controller.isCheckedIn &&
                                  !controller.isCheckedOut
                              ? controller.currentUser?.data.firstOrNull?.userid
                              : null,
                        ),

                        const SizedBox(height: 8),
                        HomeGlassHeader(
                          name:
                              controller
                                  .currentUser
                                  ?.data
                                  .firstOrNull
                                  ?.firstName ??
                              'User',
                          designation:
                              controller
                                  .currentUser
                                  ?.professionalDetails
                                  .firstOrNull
                                  ?.designation ??
                              'Designation',
                          time: controller.currentTime,
                          date: controller.currentDate,
                        ),
                        const SizedBox(height: 30),

                        /// CLOCK IN BUTTON
                        GlassActionButton(
                          label: controller.attendanceButtonText,
                          colors: controller.attendanceGradient,
                          onPressed: controller.checkoutLocked
                              ? null
                              : controller.createAttendance,
                          icon: const CommonSvgIcon(
                            asset: AssetPath.checkIn,
                            size: 76,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 28),

                        if (controller.checkoutNotice case final notice?) ...[
                          HomeAttendanceCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notice.title,
                                  style: AppTheme.textStyle(
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  notice.message,
                                  style: AppTheme.textStyle(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        AttendanceLocationCard(
                          message: controller.officeDistance,
                          address: controller.currentAddress,
                          status: controller.lastOfficeLocationStatus,
                          officeRadius: controller.isOfficeEmployee
                              ? HomeController.officeRadius
                              : null,
                          reading: controller.officeLocationReading,
                          isChecking: controller.isVerifyingOfficeLocation,
                          onOpenSettings:
                              controller.locationSettingsTarget == null
                              ? null
                              : controller.openAttendanceLocationSettings,
                          onRefreshLocation:
                              controller.isOfficeEmployee &&
                                  controller.lastOfficeLocationStatus !=
                                      OfficeLocationStatus.inside
                              ? controller.refreshOfficeLocation
                              : null,
                        ),

                        const SizedBox(height: 24),

                        const BiometricAttendanceBanner(),

                        /// STATS CARD
                        HomeAttendanceCard(
                          onTap: () =>
                              Get.find<DashboardController>().changeTab(1),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              _item(
                                iconPath: AssetPath.checkInIcon,
                                title: controller.checkInTime,
                                subtitle: "Clock in",
                                color: controller.attendanceColor,
                              ),

                              _item(
                                iconPath: AssetPath.checkOutIcon,
                                title: controller.checkOutTime,
                                subtitle: "Check out",
                                color: controller.attendanceColor,
                              ),

                              _item(
                                iconPath: AssetPath.timeIcon,
                                title: controller.liveTotalHours,
                                subtitle: "Total hours",
                                color: controller.attendanceColor,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _item({
    required String iconPath,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Column(
      children: [
        GlassIconTile(
          size: 38,
          tint: color,
          child: CommonSvgIcon(asset: iconPath, size: 20, color: color),
        ),

        const SizedBox(height: 12),

        Text(
          title,
          style: AppTheme.textStyle(size: 16, weight: FontWeight.w600),
        ),

        Text(
          subtitle,
          style: AppTheme.textStyle(size: 10, color: AppColor.kGrayTextColor),
        ),
      ],
    );
  }
}
