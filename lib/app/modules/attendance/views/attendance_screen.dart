/*
 *  Created by Yellow Strawberry LLP on 25/05/26, 2:30 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 25/05/26, 2:30 pm
 *
 */

import '../controllers/attendance_controller.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/common_app_bar.dart';
import '../widgets/attendance_list_item.dart';
import '../widgets/attendance_month_header.dart';
import '../widgets/attendance_summary_card.dart';
import '../widgets/attendance_year_picker.dart';

import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';

import '../../../shared/widgets/glass_surface.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AttendanceController>(
      builder: (controller) {
        return ScrollAwareAppBarScaffold(
          glassHeader: true,
          appBar: CommonAppBar(
            title: "Attendance",
            showBackButton: false,
            action: Padding(
              padding: const EdgeInsets.all(8.0),
              child: AttendanceYearPicker(
                selectedYear: controller.selectedYear,
                onChanged: controller.changeYear,
              ),
            ),
          ),
          body: RefreshIndicator(
            onRefresh: controller.refreshAttendance,

            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        AttendanceMonthHeader(controller: controller),
                        if (!controller.isFutureMonth) ...[
                          const SizedBox(height: 24),
                          AttendanceSummaryCard(controller: controller),
                          if (controller.reminderDay case final day?) ...[
                            const SizedBox(height: 12),
                            OutlinedButton(
                              style: glassSecondaryButtonStyle(context),
                              onPressed: controller.clearReminderDay,
                              child: Text('Day $day · Show full month'),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                if (controller.isFutureMonth ||
                    controller.filteredAttendanceList.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      title:
                          controller.attendanceList.isNotEmpty &&
                              !controller.isFutureMonth
                          ? 'No matching records'
                          : 'No attendance records',
                      icon: Icons.calendar_today_outlined,
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      14,
                      0,
                      14,
                      MediaQuery.paddingOf(context).bottom + 16,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: GlassSurface(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),

                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: AppColor.kBorderColor,
                                  ),
                                ),
                              ),

                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 70,
                                    child: Center(
                                      child: Text(
                                        "Date",
                                        style: AppTheme.textStyle(size: 10),
                                      ),
                                    ),
                                  ),

                                  Expanded(
                                    child: Text(
                                      "In",
                                      textAlign: TextAlign.center,
                                      style: AppTheme.textStyle(size: 10),
                                    ),
                                  ),

                                  Expanded(
                                    child: Text(
                                      "Out",
                                      textAlign: TextAlign.center,
                                      style: AppTheme.textStyle(size: 10),
                                    ),
                                  ),

                                  Expanded(
                                    child: Text(
                                      "Total hours",
                                      textAlign: TextAlign.center,
                                      style: AppTheme.textStyle(size: 10),
                                    ),
                                  ),

                                  SizedBox(width: 40),
                                ],
                              ),
                            ),

                            ListView.builder(
                              itemCount:
                                  controller.filteredAttendanceList.length,

                              shrinkWrap: true,

                              physics: const NeverScrollableScrollPhysics(),

                              itemBuilder: (context, index) {
                                final item =
                                    controller.filteredAttendanceList[index];
                                //AppUtils.printMessage("attendanceId -- ${item.id.toString()}");

                                return AttendanceListItem(
                                  date: item.attDate?.split('-').last ?? "--",

                                  day: item.attDay?.substring(0, 3) ?? "--",

                                  inTime: item.inTime ?? "-",

                                  outTime: item.outTime == "00:00:00"
                                      ? "-"
                                      : item.outTime ?? "-",

                                  totalHours: item.totalHours ?? "-",

                                  attendanceStatus: item.attStatus ?? "",

                                  holiday: item.holiday ?? "",

                                  statusColor: controller.getStatusColor(
                                    item.attStatus,
                                  ),

                                  attendanceData: item,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
