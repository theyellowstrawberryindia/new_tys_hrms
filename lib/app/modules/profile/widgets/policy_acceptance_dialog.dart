/*
 *  Created by Yellow Strawberry LLP
 *  Copyright (c) 2026 . All rights reserved.
 */

import '../../../shared/widgets/glass_dialog.dart';
import '../controllers/privacy_policy_controller.dart';
import '../views/privacy_policy_screen.dart';
import '../../../shared/widgets/common_confirmation_dialog.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_form_controls.dart';

class PolicyAcceptanceDialog extends GetView<PolicyController> {
  const PolicyAcceptanceDialog({super.key});

  Future<void> _readPolicy() async {
    await Get.to(() => const PrivacyPolicyScreen());
  }

  Future<void> _handleAccept() async {
    if (controller.isPolicyAccepted || !controller.isCheckboxChecked) return;

    final confirmed = await CommonConfirmationDialog.show(
      title: "Accept Policy",
      message:
          "Once accepted, this cannot be undone. Do you agree to abide by "
          "the company's policies and guidelines?",
      positiveText: "Accept",
      negativeText: "Cancel",
    );

    if (confirmed) {
      await controller.acceptPolicy();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PolicyController>(
      builder: (controller) {
        if (controller.isPolicyAccepted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (Get.isDialogOpen ?? false) Get.back();
          });
        }

        final isDark = Get.isDarkMode;
        return PopScope(
          canPop: false,
          child: GlassDialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.privacy_tip_rounded,
                  size: 44,
                  color: AppColor.kPrimaryColor,
                ),

                const SizedBox(height: 14),

                Text(
                  "Privacy Policy",
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(size: 20, weight: FontWeight.w700),
                ),

                const SizedBox(height: 10),

                Text(
                  "Please review and accept our company policy to "
                  "continue using the app.",
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    size: 14,
                    color: AppColor.kGrayTextColor,
                  ),
                ),

                const SizedBox(height: 14),

                // ── Read full policy link ──
                GestureDetector(
                  onTap: _readPolicy,
                  child: Text(
                    "Read Privacy Policy",
                    style: AppTheme.textStyle(
                      size: 13,
                      weight: FontWeight.w700,
                      color: AppColor.kPrimaryColor,
                    ).copyWith(decoration: TextDecoration.underline),
                  ),
                ),

                const SizedBox(height: 18),

                // ── Agree checkbox ──
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: controller.isCheckboxChecked,
                      activeColor: isDark
                          ? Colors.white
                          : AppColor.kPrimaryColor,
                      checkColor: isDark
                          ? AppColor.kDarkCardColor
                          : Colors.white,
                      side: BorderSide(
                        color: isDark ? Colors.white : Colors.black,
                        width: 1.5,
                      ),
                      onChanged: (value) =>
                          controller.toggleCheckbox(value ?? false),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => controller.toggleCheckbox(
                          !controller.isCheckboxChecked,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            "I agree to the company's policies and guidelines.",
                            style: AppTheme.textStyle(size: 12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // ── Accept button ──
                GlassFormButton(
                  label: "Accept Policy",
                  onPressed: controller.isCheckboxChecked
                      ? _handleAccept
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
