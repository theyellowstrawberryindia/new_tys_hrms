/*
 *  Created by Yellow Strawberry LLP on 01/06/26, 5:16 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 01/06/26, 5:16 pm
 *
 */

import '../../../shared/widgets/glass_input_decoration.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';

import 'package:intl/intl.dart';

import '../controllers/apply_leave_controller.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/common_app_bar.dart';
import '../../../shared/widgets/glass_form_controls.dart';
import '../../../shared/widgets/label.dart';
import '../widgets/leave_status_widget.dart';

import 'package:table_calendar/table_calendar.dart';

class ApplyLeaveScreen extends GetView<ApplyLeaveController> {
  const ApplyLeaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: ScrollAwareAppBarScaffold(
        glassHeader: true,
        hideOnScroll: false,
        appBar: const CommonAppBar(
          title: "Apply Leave",
          leading: GlassFormCloseButton(),
        ),

        body: GetBuilder<ApplyLeaveController>(
          builder: (controller) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),

              child: Column(
                children: [
                  GlassSurface(
                    padding: const EdgeInsets.all(8),
                    child: LeaveStatusWidget(controller: controller),
                  ),

                  const SizedBox(height: 20),

                  GlassSurface(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  controller.selectingFromDate = true;
                                },

                                child: GlassSurface(
                                  padding: const EdgeInsets.all(16),
                                  tint: Colors.amber,

                                  child: Column(
                                    children: [
                                      const Text("From Date"),

                                      const SizedBox(height: 10),

                                      Text(
                                        controller
                                                .fromDateController
                                                .text
                                                .isEmpty
                                            ? "Pick Date"
                                            : controller
                                                  .fromDateController
                                                  .text,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            if (!controller.isPastAttendanceLeave) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: GlassSurface(
                                  padding: const EdgeInsets.all(16),
                                  tint: Colors.amber,

                                  child: Column(
                                    children: [
                                      const Text("To Date"),

                                      const SizedBox(height: 10),

                                      Text(
                                        controller.toDateController.text.isEmpty
                                            ? "Pick Date"
                                            : controller.toDateController.text,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 20),

                        if (!controller.isPastAttendanceLeave)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),

                            child: Text(
                              "Requested Leave Days : "
                              "${controller.requestedLeaveDays}",

                              style: AppTheme.textStyle(
                                size: 16,

                                weight: FontWeight.w600,
                              ),
                            ),
                          ),

                        const SizedBox(height: 20),

                        if (!controller.isPastAttendanceLeave)
                          TableCalendar(
                            firstDay: DateTime.now(),

                            lastDay: DateTime.now().add(
                              const Duration(days: 30),
                            ),

                            focusedDay: controller.focusedDay,

                            selectedDayPredicate: (day) {
                              return isSameDay(controller.selectedDay, day);
                            },

                            headerStyle: HeaderStyle(
                              formatButtonVisible: false,
                              titleCentered: true,
                              titleTextStyle: AppTheme.textStyle(
                                context: context,
                                weight: FontWeight.w700,
                              ),
                            ),
                            calendarStyle: CalendarStyle(
                              selectedDecoration: BoxDecoration(
                                color: AppTheme.primaryColor(context),
                                shape: BoxShape.circle,
                              ),
                              todayDecoration: BoxDecoration(
                                color: AppTheme.primaryColor(context)
                                    .withValues(alpha: .20),
                                shape: BoxShape.circle,
                              ),
                              todayTextStyle: AppTheme.textStyle(
                                context: context,
                              ),
                            ),

                            onDaySelected: (selectedDay, focusedDay) {
                              controller.selectedDay = selectedDay;

                              controller.focusedDay = focusedDay;

                              if (controller.selectingFromDate) {
                                controller.fromDate = selectedDay;

                                controller.fromDateController.text = DateFormat(
                                  'dd MMM yyyy',
                                ).format(selectedDay);

                                controller.selectingFromDate = false;
                              } else {
                                controller.toDate = selectedDay;

                                controller.toDateController.text = DateFormat(
                                  'dd MMM yyyy',
                                ).format(selectedDay);

                                controller.selectingFromDate = true;
                              }

                              controller.calculateLeaveDays();

                              controller.update();
                            },
                          ),

                        Label(text: "Reason"),

                        const SizedBox(height: 10),

                        TextFormField(
                          controller: controller.leaveReasonController,

                          maxLines: 4,

                          decoration: glassInputDecoration(
                            context,
                            hintText: "Enter leave reason",
                          ),
                          style: AppTheme.textStyle(context: context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  GlassFormButton(
                    label: "Request Leave",
                    onPressed: controller.applyLeave,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
