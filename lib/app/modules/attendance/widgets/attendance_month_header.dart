/*
 *  Created by Yellow Strawberry LLP on 01/06/26, 2:53 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 01/06/26, 2:53 pm
 *
 */

import '../controllers/attendance_controller.dart';
import '../../../shared/packages.dart';

import '../../../shared/widgets/glass_surface.dart';

class AttendanceMonthHeader extends StatelessWidget {
  final AttendanceController controller;

  const AttendanceMonthHeader({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),

        SizedBox(
          height: 38,
          child: ListView.builder(
            controller: controller.monthScrollController,
            scrollDirection: Axis.horizontal,

            itemCount: controller.months.length,

            itemBuilder: (context, index) {
              final isSelected = controller.selectedMonth == index + 1;

              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GlassSurface(
                  radius: const BorderRadius.all(Radius.circular(24)),
                  emphasized: isSelected,
                  child: InkWell(
                    onTap: () => controller.changeMonth(index + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Center(
                        child: Text(
                          controller.months[index],
                          style: AppTheme.textStyle(weight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
