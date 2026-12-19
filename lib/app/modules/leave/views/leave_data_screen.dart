import 'package:hrms_ys/app/shared/packages.dart';

import '../../../shared/widgets/empty_state.dart';

import '../controllers/leave_data_controller.dart';
import '../data/models/leave_data.dart';
import '../../../shared/widgets/common_app_bar.dart';
import '../../../shared/widgets/glass_dropdown.dart';
import '../../../shared/widgets/glass_form_controls.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';

class LeaveDataPage extends GetView<LeaveDataController> {
  const LeaveDataPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScrollAwareAppBarScaffold(
      glassHeader: true,
      hideOnScroll: false,
      appBar: const CommonAppBar(title: 'Leave Data'),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LeaveDataToolbar(),
              const SizedBox(height: 16),
              const Expanded(child: LeaveDataTable()),
            ],
          ),
        ),
      ),
    );
  }
}

class LeaveDataToolbar extends GetView<LeaveDataController> {
  const LeaveDataToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.selectedTerm.value;
      return GlassSurface(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: GlassDropdown<LeaveTerm>(
                value: selected,
                options: {
                  for (final term in controller.terms) term: term.label,
                },
                icon: Icons.calendar_today_outlined,
                tooltip: 'Select leave term',
                expanded: true,
                onChanged: controller.onTermChanged,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 92,
              child: GlassFormButton(
                label: 'Filter',
                onPressed: selected == null || controller.terms.isEmpty
                    ? null
                    : controller.onFilterPressed,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class LeaveDataTable extends GetView<LeaveDataController> {
  const LeaveDataTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.errorMessage.value != null) {
        return Center(
          child: Text(
            controller.errorMessage.value!,
            style: AppTheme.textStyle(color: AppColor.kErrorColor),
          ),
        );
      }

      if (controller.rows.isEmpty) {
        return const EmptyState(
          title: 'No leave records',
          icon: Icons.event_busy_outlined,
        );
      }

      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: controller.rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final row = controller.rows[index];
          final color = controller.getStatusColor(row.attStatus);

          return GlassSurface(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// STATUS ICON
                GlassIconTile(
                  tint: color,
                  child: Icon(_getIcon(row.attStatus), color: color, size: 20),
                ),
                const SizedBox(width: 12),

                /// CONTENT
                Expanded(
                  child: Column(
                    children: [
                      /// DATE + DAY
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Date",
                                  style: AppTheme.textStyle(
                                    size: 14,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  row.attDate ?? '-',
                                  style: AppTheme.textStyle(
                                    size: 10,
                                    color: AppColor.kGrayTextColor,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "Day",
                                  style: AppTheme.textStyle(
                                    size: 14,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  row.attDay ?? '-',
                                  textAlign: TextAlign.end,
                                  style: AppTheme.textStyle(
                                    size: 10,
                                    color: AppColor.kGrayTextColor,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      /// IN TIME + OUT TIME
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "In Time",
                                  style: AppTheme.textStyle(
                                    size: 14,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  row.inTime ?? '-',
                                  style: AppTheme.textStyle(
                                    size: 10,
                                    color: AppColor.kCheckOutGreen_2,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "Out Time",
                                  style: AppTheme.textStyle(
                                    size: 14,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  row.outTime ?? '-',
                                  textAlign: TextAlign.end,
                                  style: AppTheme.textStyle(
                                    size: 10,
                                    color: AppColor.kCheckOutRed_2,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      /// TOTAL HOURS + STATUS
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Total Hours",
                                  style: AppTheme.textStyle(
                                    size: 14,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  row.totalHours ?? '-',
                                  style: AppTheme.textStyle(
                                    size: 10,
                                    color: AppColor.kGrayTextColor,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "Status",
                                style: AppTheme.textStyle(
                                  size: 14,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              _statusChip(row.attStatus ?? '-', color),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _statusChip(String text, Color color) {
    return GlassSurface(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      radius: BorderRadius.circular(30),
      tint: color,
      child: Text(
        text,
        style: AppTheme.textStyle(
          size: 10,
          weight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  IconData _getIcon(String? status) {
    switch ((status ?? '').toLowerCase()) {
      case "late":
        return Icons.access_time_rounded;

      case "absent":
        return Icons.close_rounded;

      case "leave":
        return Icons.event_busy_rounded;

      case "halfday":
        return Icons.timelapse_rounded;

      default:
        return Icons.circle;
    }
  }
}
