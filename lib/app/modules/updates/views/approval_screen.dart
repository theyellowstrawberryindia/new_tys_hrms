/*
 *  Created by Yellow Strawberry LLP on 06/06/26, 2:04 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 06/06/26, 2:04 pm
 *
 */

import 'package:intl/intl.dart';

import '../controllers/update_controller.dart';
import '../data/models/update_item_model.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/glass_surface.dart';
import 'approval_detail_screen.dart';

class ApprovalScreen extends GetView<UpdateController> {
  const ApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final valueColor = Theme.of(context).colorScheme.onSurface;

    return GetBuilder<UpdateController>(
      builder: (controller) => RefreshIndicator(
        onRefresh: controller.refreshUpdates,
        child: controller.approvalList.isEmpty
            ? const EmptyState(
                scrollable: true,
                title: 'No approvals',
                icon: Icons.fact_check_outlined,
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + MediaQuery.paddingOf(context).bottom,
                ),
                itemCount: controller.approvalList.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = controller.approvalList[index];
                  final status = item.status ?? '';
                  final color = controller.getStatusColor(status);
                  return GlassSurface(
                    radius: const BorderRadius.all(Radius.circular(18)),
                    tint: color,
                    child: InkWell(
                      onTap: () =>
                          Get.to(() => ApprovalDetailScreen(item: item)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GlassIconTile(
                              size: 36,
                              tint: color,
                              child: Icon(
                                _getIcon(status),
                                color: color,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: _field(
                                          'Type',
                                          _getType(item.label ?? ''),
                                          valueColor,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _field(
                                          'Date',
                                          _getDateText(item),
                                          valueColor,
                                          alignEnd: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  _field(
                                    'Reason',
                                    item.reason ?? '-',
                                    valueColor,
                                    maxLines: 2,
                                  ),
                                  if (status.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: _statusChip(status, color),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _field(
    String label,
    String value,
    Color valueColor, {
    bool alignEnd = false,
    int? maxLines,
  }) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTheme.textStyle(
          size: 10,
          color: AppColor.kGrayTextColor,
          weight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        style: AppTheme.textStyle(
          size: 12,
          weight: FontWeight.w600,
          color: valueColor,
        ),
      ),
    ],
  );

  Widget _statusChip(String text, Color color) => GlassSurface(
    tint: color,
    emphasized: true,
    radius: const BorderRadius.all(Radius.circular(24)),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Text(
      text,
      style: AppTheme.textStyle(
        size: 10,
        weight: FontWeight.w600,
        color: color,
      ),
    ),
  );

  String _getType(String label) {
    switch (label) {
      case "LV":
        return "Leave";

      case "RG":
        return "Regularization";

      case "RM":
        return "Reimbursement";

      default:
        return label;
    }
  }

  String formatDate(String? date) {
    if (date == null || date.isEmpty) {
      return "-";
    }

    try {
      DateTime parsedDate;

      /// API FORMAT
      if (date.contains('-') && date.split('-').first.length == 4) {
        parsedDate = DateTime.parse(date);
      }
      /// UI FORMAT (10-3-2025)
      else {
        parsedDate = DateFormat('d-M-yyyy').parse(date);
      }

      return DateFormat('MMMM dd yyyy').format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  String _getDateText(UpdateItem item) {
    if ((item.startDate ?? "").isNotEmpty && (item.endDate ?? "").isNotEmpty) {
      return "${formatDate(item.startDate)} - ${formatDate(item.endDate)}";
    }

    if ((item.createdAt ?? "").isNotEmpty) {
      return formatDate(item.createdAt);
    }

    return "-";
  }

  IconData _getIcon(String status) {
    switch (status.toLowerCase()) {
      case "approved":
        return Icons.arrow_outward_rounded;

      case "rejected":
        return Icons.south_east_rounded;

      default:
        return Icons.arrow_back_rounded;
    }
  }
}
