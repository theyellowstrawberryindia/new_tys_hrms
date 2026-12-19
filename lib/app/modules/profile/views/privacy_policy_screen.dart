import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';

import 'package:flutter_html/flutter_html.dart';
import 'package:hrms_ys/app/shared/widgets/common_app_bar.dart';

import '../controllers/privacy_policy_controller.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_form_controls.dart';
import '../../../shared/widgets/common_confirmation_dialog.dart';

class PrivacyPolicyScreen extends GetView<PolicyController> {
  const PrivacyPolicyScreen({super.key});

  void _handleAccept(PolicyController controller) {
    if (controller.isPolicyAccepted || !controller.isCheckboxChecked) return;

    CommonConfirmationDialog.show(
      title: "Accept Policy",
      message: "Once accepted, this cannot be undone. Do you agree to abide by the company's policies and guidelines?",
      positiveText: "Accept",
      negativeText: "Cancel",
    ).then((confirmed) {
      if (confirmed) {
        controller.acceptPolicy();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;
    final textColor = AppTheme.textColor(context);
    final primaryColor = AppTheme.primaryColor(context);

    return GetBuilder<PolicyController>(
      builder: (controller) {
        return ScrollAwareAppBarScaffold(
          glassHeader: true,
          hideOnScroll: false,
          appBar: const CommonAppBar(title: "Company Policy"),
          body: controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : controller.policy == null
              ? Center(
                  child: Text(
                    "Policy unavailable.",
                    style: AppTheme.textStyle(color: AppColor.kGrayTextColor),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: GlassSurface(
                          padding: const EdgeInsets.all(16),
                          child: Html(
                            data: controller.policy!.body,
                            style: {
                              "body": Style(
                                margin: Margins.zero,
                                padding: HtmlPaddings.zero,
                                color: textColor,
                                fontFamily: GoogleFonts.montserrat().fontFamily,
                              ),
                              "table": Style(
                                border: Border.all(color: primaryColor),
                              ),
                              "td": Style(
                                padding: HtmlPaddings.all(8),
                                border: Border.all(
                                  color: AppColor.kBorderColor,
                                ),
                              ),
                            },
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        child: GlassSurface(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Checkbox(
                                    value: controller.isPolicyAccepted
                                        ? true
                                        : controller.isCheckboxChecked,
                                    activeColor: primaryColor,
                                    checkColor: isDark
                                        ? AppColor.kDarkCardColor
                                        : Colors.white,
                                    side: BorderSide(
                                      color: textColor,
                                      width: 1.5,
                                    ),
                                    onChanged: controller.isPolicyAccepted
                                        ? null
                                        : (value) => controller.toggleCheckbox(
                                            value ?? false,
                                          ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: controller.isPolicyAccepted
                                          ? null
                                          : () => controller.toggleCheckbox(
                                              !controller.isCheckboxChecked,
                                            ),
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 12),
                                        child: Text(
                                          "I have carefully read, understood, and agree to abide by the company's policies and guidelines.",
                                          style: AppTheme.textStyle(
                                            size: 12,
                                            color: textColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),
                              GlassFormButton(
                                label: controller.isPolicyAccepted
                                    ? "Policy Accepted"
                                    : "Accept Policy",
                                onPressed:
                                    controller.isPolicyAccepted ||
                                        !controller.isCheckboxChecked
                                    ? null
                                    : () => _handleAccept(controller),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
