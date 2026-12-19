/*
 *  Created by Yellow Strawberry LLP on 01/06/26, 3:19 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 01/06/26, 3:19 pm
 *
 */

import 'package:hrms_ys/app/modules/attendance/bindings/regularize_binding.dart';
import 'package:hrms_ys/app/modules/attendance/views/regularize_screen.dart';

import '../../leave/bindings/apply_leave_binding.dart';
import '../controllers/attendance_controller.dart';
import '../data/models/attendance_list.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_surface.dart';
import 'common_attendance_action_menu.dart';
import '../../updates/views/approval_detail_screen.dart';
import '../../leave/views/apply_leave_screen.dart';

class AttendanceListItem extends StatelessWidget {
  final String date;
  final String day;
  final String inTime;
  final String outTime;
  final String totalHours;
  final String attendanceStatus;
  final Color statusColor;
  final AttendanceData attendanceData;
  final String holiday;

  const AttendanceListItem({
    super.key,
    required this.date,
    required this.day,
    required this.inTime,
    required this.outTime,
    required this.totalHours,
    required this.attendanceStatus,
    required this.statusColor,
    required this.attendanceData,
    required this.holiday,

  });

  @override
  Widget build(BuildContext context) {
    final status = attendanceStatus.trim().toLowerCase();

    final isWeeklyOff = status == "weekly off";

    final isHoliday = status == "holiday";

    final isNonWorkingDay = isWeeklyOff || isHoliday;

    final holidayText = isHoliday
        ? (holiday.trim().isNotEmpty && holiday.trim() != "0"
        ? "Holiday (${holiday.trim()})"
        : "Holiday")
        : attendanceStatus.trim();
    return InkWell(
      onTap: attendanceData.isApplied == 1
          ? () async {
        Loader.showLoader();

        final controller = Get.find<AttendanceController>();

        final item = await controller.findApprovalForAttendance(
          attendanceData.attDate,
        );

        Loader.hideLoader();

        if (item != null) {
          Get.to(() => ApprovalDetailScreen(item: item));
        } else {
          Toast.error(message: "Details not found");
        }
      }
          : null,

      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 12,
        ),

        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColor.kBorderColor,
              width: 1,
            ),
          ),
        ),

        child: Row(
          children: [
            SizedBox.square(
              dimension: 44,
              child: GlassSurface(
                key: const ValueKey('attendance date glass'),
                radius: const BorderRadius.all(Radius.circular(11)),
                tint: statusColor,
                emphasized: true,
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        date,
                        style: AppTheme.textStyle(
                          context: context,
                          size: 14,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        day,
                        style: AppTheme.textStyle(
                          context: context,
                          size: 10,
                          weight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            /// WEEKLY OFF
            /// Replaces In + Out + Total Hours
            /// WEEKLY OFF / HOLIDAY
            /// Replaces In + Out + Total Hours
            if (isNonWorkingDay)
              Expanded(
                flex: 3,
                child: Center(
                  child: Text(
                    isHoliday
                        ? holidayText
                        : attendanceStatus.trim(),

                    textAlign: TextAlign.center,

                    style: AppTheme.textStyle(
                      size: 14,
                      weight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              )
            else ...[
              /// IN TIME
              Expanded(
                child: Text(
                  inTime,
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    size: 14,
                    weight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),

              /// OUT TIME
              Expanded(
                child: Text(
                  outTime,
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    size: 14,
                    weight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),

              /// TOTAL HOURS
              Expanded(
                child: Text(
                  totalHours,
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    size: 14,
                    weight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],

            /// APPLIED ICON
            if (attendanceData.isApplied == 1)
              const Padding(
                padding: EdgeInsets.only(right: 6),
                child: GlassIconTile(
                  size: 27,
                  tint: AppColor.kSuccessColor,
                  child: Icon(
                    Icons.check_rounded,
                    color: AppColor.kSuccessColor,
                    size: 18,
                  ),
                ),
              ),

            /// MORE
            if (attendanceData.isApplied == 0)
              CommonAttendanceActionMenu(
                onRegularize: () {
                  Get.to(
                        () => const RegularizeScreen(),
                    binding: RegularizeBinding(),
                    arguments: attendanceData,
                  );
                },

                onApplyLeave: () {
                  Get.to(
                        () => ApplyLeaveScreen(),
                    binding: ApplyLeaveBinding(),
                    arguments: attendanceData,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}