/*
 *  Created by Yellow Strawberry LLP
 */

import 'package:intl/intl.dart';

import '../../../shared/packages.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/common_app_bar.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';
import '../controllers/update_controller.dart';
import '../widgets/holiday_thumbnail.dart';

class HolidayScreen extends GetView<UpdateController> {
  const HolidayScreen({super.key, this.showAppBar = false});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final dateColor = AppTheme.iconColor(context);
    final body = GetBuilder<UpdateController>(
      builder: (controller) => RefreshIndicator(
        onRefresh: controller.refreshUpdates,
        child: controller.holidayList.isEmpty
            ? const EmptyState(
                scrollable: true,
                title: 'No holidays',
                icon: Icons.event_available_outlined,
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + MediaQuery.paddingOf(context).bottom,
                ),
                itemCount: controller.holidayList.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = controller.holidayList[index];
                  final date = DateTime.tryParse(item.holidayDate ?? '');
                  return GlassSurface(
                    radius: const BorderRadius.all(Radius.circular(18)),
                    tint: AppColor.kPrimaryColor,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        HolidayThumbnail(holidayName: item.holidayName),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 6,
                          child: Text(
                            item.holidayName ?? '',
                            style: AppTheme.textStyle(
                              context: context,
                              size: 14,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 5,
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: GlassSurface(
                              radius: BorderRadius.circular(12),
                              emphasized: true,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    date == null
                                        ? item.holidayDate ?? '-'
                                        : DateFormat('MMM d, yyyy')
                                              .format(date),
                                    textAlign: TextAlign.end,
                                    style: AppTheme.textStyle(
                                      context: context,
                                      size: 11,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  if (date != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      DateFormat('EEEE').format(date),
                                      textAlign: TextAlign.end,
                                      style: AppTheme.textStyle(
                                        context: context,
                                        size: 10,
                                        color: dateColor,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
    return showAppBar
        ? ScrollAwareAppBarScaffold(
            glassHeader: true,
            appBar: const CommonAppBar(title: 'Holiday List'),
            body: body,
          )
        : body;
  }
}
