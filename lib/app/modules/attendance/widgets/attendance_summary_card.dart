/*
 *  Created by Yellow Strawberry LLP
 */

import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../controllers/attendance_controller.dart';

class AttendanceSummaryCard extends StatelessWidget {
  const AttendanceSummaryCard({super.key, required this.controller});

  final AttendanceController controller;

  @override
  Widget build(BuildContext context) {
    final filters = [
      (
        AttendanceFilter.present,
        'Present',
        controller.presentDays,
        AppColor.kSuccessColor,
      ),
      (
        AttendanceFilter.absent,
        'Absent',
        controller.absentDays,
        AppColor.kErrorColor,
      ),
      (AttendanceFilter.late, 'Late', controller.lateDays, Colors.amber),
      (AttendanceFilter.leave, 'Leave', controller.leaveDays, Colors.blue),
      (
        AttendanceFilter.halfDay,
        'Half day',
        controller.halfDays,
        Colors.purple,
      ),
    ];
    final workingDays = controller.workingDays;
    final reportedDays =
        controller.attendanceResponse?.attendanceCount?.workingDays ?? 0;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _AttendanceTotal(
                label: 'Days',
                value: '${controller.presentDays}/$workingDays',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _AttendanceTotal(
                label: 'Hours',
                value:
                    '${controller.completedHours}/${controller.workingHoursInMonth}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 6.0;
            final columns =
                constraints.maxWidth >= 330 &&
                    MediaQuery.textScalerOf(context).scale(12) <= 15
                ? 5
                : 3;
            final itemWidth =
                (constraints.maxWidth - (columns - 1) * gap) / columns;
            return Wrap(
              alignment: WrapAlignment.center,
              spacing: gap,
              runSpacing: 8,
              children: [
                for (final (filter, label, count, color) in filters)
                  SizedBox(
                    width: itemWidth,
                    child: _AttendanceFilterTile(
                      label: label,
                      value: '$count/$reportedDays',
                      color: color,
                      progress: workingDays > 0 ? count / workingDays : 0,
                      selected: controller.selectedFilter == filter,
                      onTap: () => controller.filterAttendance(filter),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _AttendanceTotal extends StatelessWidget {
  const _AttendanceTotal({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          label,
          style: AppTheme.textStyle(
            context: context,
            size: 13,
            color: colors.onSurfaceVariant,
            weight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(colors.onSurface, colors.primary, .23)!,
                colors.onSurface,
              ],
            ).createShader(bounds),
            child: Text(
              value,
              maxLines: 1,
              style: AppTheme.textStyle(
                context: context,
                size: 28,
                color: colors.onSurface,
                weight: FontWeight.w700,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
        ),
      ],
    );
  }
}

class _AttendanceFilterTile extends StatelessWidget {
  const _AttendanceFilterTile({
    required this.label,
    required this.value,
    required this.color,
    required this.progress,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String value;
  final Color color;
  final double progress;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const radius = BorderRadius.all(Radius.circular(16));

    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? color.withValues(alpha: .12) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? color.withValues(alpha: .45) : Colors.transparent,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
            child: Column(
              children: [
                GlassIconTile(
                  size: 40,
                  tint: color,
                  child: SizedBox.square(
                    dimension: 28,
                    child: CircularProgressIndicator(
                      value: progress.clamp(0, 1),
                      strokeWidth: 4,
                      backgroundColor: color.withValues(alpha: .17),
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    context: context,
                    size: 12,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    context: context,
                    size: 10,
                    weight: FontWeight.w600,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
