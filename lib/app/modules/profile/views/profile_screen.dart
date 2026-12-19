/*
 *  Created by Yellow Strawberry LLP on 25/05/26, 2:31 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 25/05/26, 2:31 pm
 *
 */

import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/glass_heading_text.dart';

import 'package:hrms_ys/app/shared/widgets/common_app_bar.dart';

import '../../dashboard/controllers/dashboard_controller.dart';
import '../../attendance/widgets/biometric_attendance_setting.dart';
import '../controllers/profile_controller.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/company_social_links.dart';
import '../../../shared/widgets/common_svg_icon.dart';

import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return ScrollAwareAppBarScaffold(
      glassHeader: true,
      appBar: CommonAppBar(title: "Profile", showBackButton: false),
      body: GetBuilder<ProfileController>(
        builder: (controller) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.paddingOf(context).bottom,
            ),

            child: Column(
              children: [
                /// PROFILE IMAGE
                Stack(
                  alignment: Alignment.bottomRight,

                  children: [
                    GlassSurface(
                      padding: const EdgeInsets.all(6),
                      radius: const BorderRadius.all(Radius.circular(77)),
                      tint: primary,
                      emphasized: true,
                      child: SizedBox.square(
                        dimension: 142,
                        child: ClipOval(
                          child: controller.profileImageUrl.isNotEmpty
                              ? Image.network(
                                  controller.profileImageUrl,
                                  fit: BoxFit.cover,
                                  key: ValueKey(controller.profileImageUrl),
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;

                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  },
                                  errorBuilder: (_, _, _) {
                                    return Image.asset(
                                      AssetPath.defaultProfile,
                                      fit: BoxFit.cover,
                                    );
                                  },
                                )
                              : Image.asset(
                                  AssetPath.defaultProfile,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                    ),

                    GlassSurface(
                      radius: BorderRadius.circular(24),
                      tint: primary,
                      emphasized: true,
                      child: IconButton(
                        tooltip: "Edit profile photo",
                        onPressed: controller.changeProfilePhoto,
                        icon: Icon(
                          Icons.edit_outlined,
                          color: AppTheme.iconColor(context),
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                GlassHeadingText(
                  controller.userName,
                  fontSize: 24,
                  maxLines: 2,
                ),

                const SizedBox(height: 5),

                Text(
                  controller.designation,
                  style: AppTheme.textStyle(
                    size: 16,
                    color: AppColor.kGrayTextColor,
                    weight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 40),

                /// MY ACCOUNT
                Align(
                  alignment: Alignment.centerLeft,

                  child: Text(
                    "MY ACCOUNT",
                    style: AppTheme.textStyle(
                      size: 10,
                      color: AppColor.kGrayTextColor,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                GridView.count(
                  shrinkWrap: true,

                  physics: const NeverScrollableScrollPhysics(),

                  crossAxisCount: 3,

                  mainAxisSpacing: 15,

                  crossAxisSpacing: 15,

                  childAspectRatio: .95,

                  children: [
                    _menuCard(
                      context,
                      title: "ID Card",
                      icon: AssetPath.idCardIcon,
                      onTap: controller.openIdCard,
                    ),

                    _menuCard(
                      context,
                      title: "Contact",
                      icon: AssetPath.contactIcon,
                      onTap: controller.openContact,
                    ),

                    _menuCard(
                      context,
                      title: "Professional",
                      icon: AssetPath.professionalIcon,
                      onTap: controller.openProfessional,
                    ),

                    _menuCard(
                      context,
                      title: "Personal",
                      icon: AssetPath.personalIcon,
                      onTap: controller.openPersonal,
                    ),

                    _menuCard(
                      context,
                      title: "Bank",
                      icon: AssetPath.bankIcon,
                      onTap: controller.openBank,
                    ),

                    _menuCard(
                      context,
                      title: "Family",
                      icon: AssetPath.familyIcon,
                      onTap: controller.openFamily,
                    ),
                    _menuCard(
                      context,
                      title: "Education",
                      icon: AssetPath.educationDetails,
                      onTap: controller.openEducation,
                    ),
                    _menuCard(
                      context,
                      title: "Work Experience",
                      icon: AssetPath.workExperience,
                      onTap: controller.openWorkExperience,
                    ),

                    _menuCard(
                      context,
                      title: "Project",
                      icon: AssetPath.projectDetails,
                      onTap: controller.openProject,
                    ),
                    if (controller.canApplyLeave)
                      _menuCard(
                        context,
                        title: "Apply Leave",
                        icon: AssetPath.applyLeaveIcon,
                        onTap: controller.openApplyLeave,
                      ),
                    _menuCard(
                      context,
                      title: "Holiday List",
                      icon: AssetPath.holidayIcon,
                      onTap: controller.openHoliday,
                    ),
                  ],
                ),

                const SizedBox(height: 35),

                /// SETTINGS
                Align(
                  alignment: Alignment.centerLeft,

                  child: Text(
                    "SETTINGS",
                    style: AppTheme.textStyle(
                      size: 10,
                      color: AppColor.kGrayTextColor,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: _settingCard(
                        context,
                        title: "Notifications",
                        icon: Icons.notifications_none_rounded,
                        onTap: controller.notificationSetting,
                      ),
                    ),

                    const SizedBox(width: 15),

                    Expanded(
                      child: _settingCard(
                        context,
                        title: "Display Mode",
                        icon: Icons.dark_mode_outlined,
                        onTap: controller.toggleTheme,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                BiometricAttendanceSetting(
                  builder: (context, enabled, onChanged) => _settingCard(
                    context,
                    title: "Biometric attendance",
                    icon: Icons.fingerprint,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    minHeight: 68,
                    fontSize: 14,
                    onTap: () => onChanged(!enabled),
                    trailing: Switch(
                      value: enabled,
                      thumbColor: const WidgetStatePropertyAll(
                        AppColor.kPrimaryColor,
                      ),
                      trackColor: WidgetStateProperty.resolveWith(
                        (states) => AppColor.kPrimaryColor.withValues(
                          alpha: states.contains(WidgetState.selected)
                              ? .45
                              : .12,
                        ),
                      ),
                      trackOutlineColor: const WidgetStatePropertyAll(
                        AppColor.kPrimaryColor,
                      ),
                      onChanged: onChanged,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                GetBuilder<DashboardController>(
                  builder: (dashboard) {
                    final version = dashboard.availableUpdateVersion;
                    if (version == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _settingCard(
                        context,
                        title: "Update available · $version",
                        icon: Icons.system_update_outlined,
                        onTap: dashboard.openAppStore,
                        trailing: Icon(
                          Icons.open_in_new_rounded,
                          size: 16,
                          color: AppTheme.iconColor(context),
                        ),
                      ),
                    );
                  },
                ),

                /// Privacy Policy
                InkWell(
                  onTap: controller.openPrivacyPolicy,

                  child: GlassSurface(
                    radius: BorderRadius.circular(18),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 18,
                    ),

                    child: Row(
                      children: [
                        GlassIconTile(
                          size: 32,
                          child: Icon(
                            Icons.privacy_tip_outlined,
                            size: 18,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Text(
                          "Privacy Policy",
                          style: AppTheme.textStyle(
                            size: 14,
                            weight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),

                        const Spacer(),

                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// LOGOUT
                InkWell(
                  onTap: controller.logout,

                  child: GlassSurface(
                    radius: BorderRadius.circular(18),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 18,
                    ),

                    child: Row(
                      children: [
                        GlassIconTile(
                          size: 32,
                          child: Icon(
                            Icons.logout,
                            size: 18,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Text(
                          "Logout",
                          style: AppTheme.textStyle(
                            size: 14,
                            weight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),

                        const Spacer(),

                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                Text(
                  "FOLLOW US ON",
                  style: AppTheme.textStyle(color: AppColor.kGrayTextColor),
                ),

                const SizedBox(height: 20),

                const CompanySocialLinks(),

                const SizedBox(height: 20),
                Text(
                  controller.appVersion,
                  style: AppTheme.textStyle(color: AppColor.kGrayTextColor),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _menuCard(
    BuildContext context, {
    required String title,
    required String icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,

      child: GlassSurface(
        radius: BorderRadius.circular(18),
        padding: const EdgeInsets.symmetric(horizontal: 4),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            GlassIconTile(
              child: CommonSvgIcon(
                asset: icon,
                size: 22,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTheme.textStyle(
                size: 10,
                weight: FontWeight.w600,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Widget? trailing,
    double minHeight = 0,
    double fontSize = 10,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 15,
      vertical: 18,
    ),
  }) {
    return InkWell(
      onTap: onTap,

      child: GlassSurface(
        radius: BorderRadius.circular(18),
        padding: padding,

        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Row(
            children: [
              GlassIconTile(
                size: 32,
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.secondary,
                  size: 18,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  title,
                  style: AppTheme.textStyle(
                    size: fontSize,
                    color: Theme.of(context).colorScheme.secondary,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
