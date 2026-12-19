import '../../../shared/widgets/glass_surface.dart';
import '../controllers/education_controller.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/glass_form_controls.dart';
import '../../../shared/widgets/common_confirmation_dialog.dart';
import '../widgets/profile_detail_field.dart';
import 'profile_detail_screen.dart';

class EducationDetailsScreen extends GetView<EducationDetailsController> {
  const EducationDetailsScreen({super.key});

  void _handleSave(EducationDetailsController controller) {
    if (controller.isSavingRecords || !controller.validateRecordDrafts()) {
      return;
    }

    CommonConfirmationDialog.show(
      title: "Save Changes",
      message: "Save changes to your education details?",
      positiveText: "Save",
      negativeText: "Cancel",
    ).then((confirmed) {
      if (confirmed) {
        controller.saveEducation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<EducationDetailsController>(
      builder: (controller) {
        final isEmpty = controller.courseControllers.isEmpty;
        return PopScope(
          canPop: !controller.isEditing,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            controller.cancelEdit();
          },
          child: ProfileDetailScreen(
            title: "Education",
            isEditing: controller.isEditing,
            showActionButton: !controller.isEditing && !isEmpty,
            status: ProfileSaveStatus(
              message: controller.recordSaveMessage,
              succeeded: controller.recordSaveSucceeded,
            ),
            wrapInCard: false,
            onBack: () {
              if (controller.isEditing) {
                controller.cancelEdit();
              } else {
                Get.back();
              }
            },
            onEditSave: controller.enableEdit,
            onAdd:
                !isEmpty && controller.isEditing && !controller.isSavingRecords
                ? controller.newEducation
                : null,
            emptyState: isEmpty
                ? EmptyState(
                    title: 'No education records',
                    icon: Icons.school_outlined,
                    scrollable: true,
                    onAdd: controller.isSavingRecords
                        ? null
                        : () {
                            controller.enableEdit();
                            controller.newEducation();
                          },
                  )
                : null,
            fields: [
              ...List.generate(controller.courseControllers.length, (index) {
                final row = controller.courseControllers[index];
                final readOnly =
                    !controller.isEditing ||
                    controller.isSavingRecords ||
                    controller.recordIsLocked(row);

                final bool isNewEntry =
                    index >= controller.currentUser!.education.length;
                final canDelete =
                    !readOnly &&
                    (isNewEntry ||
                        (!controller.hasSavedRows &&
                            !controller.hasExistingFieldEdits &&
                            !controller.isAddPressed));

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassSurface(
                    radius: BorderRadius.circular(18),
                    tint: Theme.of(context).primaryColor,
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        expansionAnimationStyle:
                            MediaQuery.disableAnimationsOf(context)
                            ? AnimationStyle.noAnimation
                            : const AnimationStyle(
                                duration: Duration(milliseconds: 150),
                              ),
                        key: ObjectKey(row),
                        initiallyExpanded: controller.expandedIndex == index,
                        onExpansionChanged: (expanded) {
                          controller.toggleExpansion(index, expanded);
                        },
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                        title: Text(
                          controller.courseControllers[index].text
                                  .trim()
                                  .isEmpty
                              ? "New Education"
                              : controller.courseControllers[index].text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.textStyle(weight: FontWeight.w600),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (canDelete)
                              IconButton(
                                tooltip: 'Delete education',
                                icon: const GlassIconTile(
                                  size: 32,
                                  tint: Colors.red,
                                  child: Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 18,
                                  ),
                                ),
                                onPressed: () async {
                                  if (isNewEntry) {
                                    controller.removeNewEducation(index);
                                    return;
                                  }

                                  final confirmed =
                                      await CommonConfirmationDialog.show(
                                        title: "Delete Education",
                                        message: "Are you sure you want to delete this education entry?",
                                        positiveText: "Delete",
                                        negativeText: "Cancel",
                                        positiveColor: Colors.red,
                                      );

                                  if (confirmed) {
                                    controller.deleteEducation(index);
                                  }
                                },
                              ),
                            const SizedBox(width: 4),
                            Icon(
                              controller.expandedIndex == index
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                            ),
                          ],
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        children: [
                          ProfileDetailField(
                            errorText: controller.recordFieldError(
                              row,
                              'course_name',
                            ),
                            title: "Course Name",
                            maxLength: 100,
                            minLength: 2,
                            controller: controller.courseControllers[index],
                            readOnly: readOnly,
                          ),
                          ProfileDetailField(
                            errorText: controller.recordFieldError(
                              row,
                              'university_name',
                            ),
                            title: "University",
                            maxLength: 100,
                            minLength: 2,
                            controller: controller.universityControllers[index],
                            readOnly: readOnly,
                          ),
                          ProfileDetailField(
                            errorText: controller.recordFieldError(
                              row,
                              'grade',
                            ),
                            title: "Grade",
                            controller: controller.gradeControllers[index],
                            readOnly: readOnly,
                          ),
                          ProfileDetailField(
                            errorText: controller.recordFieldError(
                              row,
                              'start_date',
                            ),
                            title: "Start Date",
                            controller: controller.startDateControllers[index],
                            readOnly: readOnly,
                            isDateField: true,
                            onTap: !readOnly
                                ? () => controller.pickStartDate(index)
                                : null,
                          ),
                          ProfileDetailField(
                            errorText: controller.recordFieldError(
                              row,
                              'end_date',
                            ),
                            title: "End Date",
                            controller: controller.endDateControllers[index],
                            readOnly: readOnly,
                            isDateField: true,
                            onTap: !readOnly
                                ? () => controller.pickEndDate(index)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              if (controller.isSavingRecords)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (controller.isEditing)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    children: [
                      if (controller.isAddPressed ||
                          controller.hasExistingFieldEdits ||
                          controller.hasSavedRows) ...[
                        GlassFormButton(
                          label: "Save Education",
                          onPressed: () => _handleSave(controller),
                        ),
                        const SizedBox(height: 12),
                      ],
                      GlassFormButton(
                        label: "Cancel",
                        filled: false,
                        onPressed: controller.cancelEdit,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
