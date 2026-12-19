/*
 *  Created by Yellow Strawberry LLP on 25/05/26, 2:32 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 25/05/26, 2:32 pm
 *
 */

import 'package:hrms_ys/app/shared/widgets/common_app_bar.dart';

import '../../../shared/packages.dart';
import '../controllers/update_controller.dart';
import '../../../shared/widgets/common_svg_icon.dart';
import '../../../shared/widgets/glass_surface.dart';
import 'approval_screen.dart';
import 'holiday_screen.dart';
import 'notification_screen.dart';

import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';

class UpdateScreen extends GetView<UpdateController> {
  const UpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UpdateController>(
      builder: (controller) {
        return ScrollAwareAppBarScaffold(
          glassHeader: true,
          scrollPage: controller.selectedTab,
          appBar: CommonAppBar(title: "Updates", showBackButton: false),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                child: GlassSurface(
                  radius: const BorderRadius.all(Radius.circular(18)),
                  padding: const EdgeInsets.all(4),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _tabItem(
                          context: context,
                          title: "APPROVALS",
                          icon: AssetPath.approvalIcon,
                          selected: controller.selectedTab == 0,
                          onTap: () => controller.changeTab(0),
                        ),

                        _tabItem(
                          context: context,
                          title: "HOLIDAY",
                          icon: AssetPath.holidayIcon,
                          selected: controller.selectedTab == 1,
                          onTap: () => controller.changeTab(1),
                        ),

                        _tabItem(
                          context: context,
                          title: "NOTIFICATIONS",
                          icon: AssetPath.notificationIcon,
                          selected: controller.selectedTab == 2,
                          onTap: () => controller.changeTab(2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Expanded(
                child: PageView(
                  controller: controller.pageController,

                  onPageChanged: controller.onPageChanged,

                  children: const [
                    ApprovalScreen(),
                    HolidayScreen(),
                    NotificationScreen(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabItem({
    required BuildContext context,
    required String title,
    required String icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final foreground = selected
        ? AppColor.kPrimaryColor
        : AppColor.kGrayTextColor;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? AppColor.kPrimaryColor.withValues(alpha: .18)
                  : null,
              borderRadius: const BorderRadius.all(Radius.circular(15)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GlassIconTile(
                  size: 34,
                  tint: foreground,
                  child: CommonSvgIcon(
                    asset: icon,
                    size: 20,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    size: 10,
                    weight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 5),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected ? foreground : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: const SizedBox(width: 18, height: 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
