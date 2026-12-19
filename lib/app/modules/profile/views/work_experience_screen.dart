import '../../../shared/widgets/glass_surface.dart';
import '../controllers/work_experience_controller.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/glass_form_controls.dart';
import '../../../shared/widgets/common_confirmation_dialog.dart';
import '../widgets/profile_detail_field.dart';
import 'profile_detail_screen.dart';

class WorkExperienceScreen extends GetView<WorkExperienceController> {
  const WorkExperienceScreen({super.key});

  void _handleSave(WorkExperienceController controller) {
    if (controller.isSavingRecords || !controller.validateRecordDrafts()) {
      return;
    }

    CommonConfirmationDialog.show(
      title: "Save Changes",
      message: "Save changes to your work experience?",
      positiveText: "Save",
      negativeText: "Cancel",
    ).then((confirmed) {
      if (confirmed) {
        controller.saveWorkExperience();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WorkExperienceController>(
      builder: (controller) {
        final isEmpty = controller.companyControllers.isEmpty;
        return PopScope(
          canPop: !controller.isEditing,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            controller.cancelEdit();
          },
          child: ProfileDetailScreen(
            title: "Work Experience",
            isEditing: controller.isEditing,
            // Edit icon only shown in read-only mode.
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
                ? controller.newWorkExperience
                : null,
            emptyState: isEmpty
                ? EmptyState(
                    title: 'No work experience',
                    icon: Icons.work_outline_rounded,
                    scrollable: true,
                    onAdd: controller.isSavingRecords
                        ? null
                        : () {
                            controller.enableEdit();
                            controller.newWorkExperience();
                          },
                  )
                : null,
            fields: [
              ...List.generate(controller.companyControllers.length, (index) {
                final row = controller.companyControllers[index];
                final readOnly =
                    !controller.isEditing ||
                    controller.isSavingRecords ||
                    controller.recordIsLocked(row);

                final bool isNewEntry =
                    index >= controller.currentUser!.workExperience.length;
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
                          controller.companyControllers[index].text
                                  .trim()
                                  .isEmpty
                              ? "New Work Experience"
                              : controller.companyControllers[index].text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.textStyle(weight: FontWeight.w600),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (canDelete)
                              IconButton(
                                tooltip: 'Delete work experience',
                                icon: const GlassIconTile(
                                  size: 32,
                                  tint: Colors.grey,
                                  child: Icon(
                                    Icons.delete_outline,
                                    color: Colors.grey,
                                    size: 18,
                                  ),
                                ),
                                onPressed: () async {
                                  if (isNewEntry) {
                                    controller.removeNewWorkExperience(index);
                                    return;
                                  }

                                  final confirmed =
                                      await CommonConfirmationDialog.show(
                                        title: "Delete Work Experience",
                                        message: "Are you sure you want to delete this work experience?",
                                        positiveText: "Delete",
                                        negativeText: "Cancel",
                                        positiveColor: Colors.red,
                                      );

                                  if (confirmed) {
                                    controller.deleteWorkExperience(index);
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
                              'compony_name',
                            ),
                            title: "Company Name",
                            maxLength: 100,
                            minLength: 2,
                            controller: controller.companyControllers[index],
                            readOnly: readOnly,
                          ),
                          ProfileDetailField(
                            errorText: controller.recordFieldError(
                              row,
                              'designation',
                            ),
                            title: "Designation",
                            maxLength: 100,
                            minLength: 2,
                            controller:
                                controller.designationControllers[index],
                            readOnly: readOnly,
                          ),
                          ProfileDetailField(
                            errorText: controller.recordFieldError(row, 'exp'),
                            title: "Experience",
                            maxLength: 50,
                            minLength: 1,
                            controller: controller.expControllers[index],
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
                          label: "Save Work Experience",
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
