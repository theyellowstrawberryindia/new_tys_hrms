/*
 *  Created by Yellow Strawberry LLP on 01/06/26, 5:15 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 01/06/26, 5:15 pm
 *
 */

import 'dart:io';

import '../../../shared/packages.dart';
import '../../../shared/widgets/common_app_bar.dart';
import '../../../shared/widgets/common_textfield.dart';
import '../../../shared/widgets/glass_form_controls.dart';
import '../../../shared/widgets/glass_input_decoration.dart';
import '../../../shared/widgets/glass_dropdown.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/label.dart';
import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';
import '../controllers/regularize_controller.dart';

class RegularizeScreen extends GetView<RegularizeController> {
  const RegularizeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final iconColor = AppTheme.iconColor(context);
    final clockIcon = Padding(
      padding: const EdgeInsets.all(6),
      child: GlassIconTile(
        size: 32,
        child: Icon(Icons.access_time, size: 18, color: iconColor),
      ),
    );

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: ScrollAwareAppBarScaffold(
        glassHeader: true,
        hideOnScroll: false,
        appBar: const CommonAppBar(
          title: "Regularize",
          leading: GlassFormCloseButton(),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassSurface(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Label(text: "Email*"),
                      const SizedBox(height: 8),
                      CommonTextField(
                        controller: controller.regularizeEmailController,
                        hintText: "",
                        isFocused: false,
                        readOnly: true,
                      ),
                      const SizedBox(height: 16),
                      Label(text: "Date*"),
                      const SizedBox(height: 8),
                      CommonTextField(
                        controller: controller.regularizeDateController,
                        hintText: "",
                        isFocused: false,
                        readOnly: true,
                      ),
                      const SizedBox(height: 16),
                      Label(text: "Regularization Type*"),
                      const SizedBox(height: 8),
                      GetBuilder<RegularizeController>(
                        builder: (c) => GlassDropdown<String>(
                          value: c.selectedRegularizationType,
                          options: const {
                            "Select": "Select",
                            "Fullday": "Full Day",
                            "Halfday": "Half Day",
                          },
                          icon: Icons.event_note_outlined,
                          tooltip: "Select regularization type",
                          expanded: true,
                          onChanged: c.changeRegularizationType,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Label(text: "Check In Time*"),
                      const SizedBox(height: 8),
                      CommonTextField(
                        controller: controller.checkInController,
                        hintText: "00:00",
                        isFocused: false,
                        readOnly: true,
                        styleReadOnly: false,
                        prefixIcon: clockIcon,
                        onTap: controller.pickCheckInTime,
                      ),
                      const SizedBox(height: 16),
                      Label(text: "Check Out Time*"),
                      const SizedBox(height: 8),
                      CommonTextField(
                        controller: controller.checkOutController,
                        hintText: "00:00",
                        isFocused: false,
                        readOnly: true,
                        styleReadOnly: false,
                        prefixIcon: clockIcon,
                        onTap: controller.pickCheckOutTime,
                      ),
                      const SizedBox(height: 16),
                      Label(text: "Reason*"),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: controller.regularizeReasonController,
                        maxLines: 4,
                        decoration: glassInputDecoration(
                          context,
                          hintText: "Enter reason here",
                        ),
                        style: AppTheme.textStyle(context: context),
                      ),
                      const SizedBox(height: 16),
                      Label(text: "Choose File (Optional)"),
                      const SizedBox(height: 12),
                      GetBuilder<RegularizeController>(
                        builder: (c) => Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            GlassSurface(
                              radius: BorderRadius.circular(16),
                              child: SizedBox.square(
                                dimension: 80,
                                child: IconButton(
                                  tooltip: 'Choose file',
                                  onPressed: c.pickRegularizeImage,
                                  icon: GlassIconTile(
                                    child: Icon(
                                      Icons.add_a_photo,
                                      color: iconColor,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (c.selectedImage case final image?)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.file(
                                  File(image.path),
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassFormButton(
                  label: "Submit",
                  onPressed: controller.submitRegularize,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
