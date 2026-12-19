/*
 *  Created by Yellow Strawberry LLP on 09/06/26, 12:03 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 09/06/26, 12:03 pm
 *
 */

// profile_detail_screen.dart

import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/glass_form_controls.dart';
import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/common_app_bar.dart';

class ProfileDetailScreen extends StatelessWidget {
  final String title;

  final bool isEditing;

  final bool wrapInCard;

  final VoidCallback? onAdd;

  final VoidCallback? onEditSave;
  final String? actionLabel;
  final VoidCallback? onBack;

  final List<Widget> fields;
  final Widget? emptyState;
  final Widget? status;

  final bool showActionButton;

  const ProfileDetailScreen({
    super.key,
    required this.title,
    required this.isEditing,
    required this.fields,
    this.status,
    this.emptyState,
    this.onEditSave,
    this.actionLabel,
    this.showActionButton = true,
    this.wrapInCard = true,
    this.onBack,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return ScrollAwareAppBarScaffold(
      glassHeader: true,
      hideOnScroll: false,
      appBar: CommonAppBar(
        title: title,
        onBack: onBack,
        actions: [
          if (onAdd != null)
            IconButton(
              icon: GlassIconTile(
                size: 32,
                child: Icon(Icons.add, color: AppTheme.primaryColor(context)),
              ),
              tooltip: 'Add',
              onPressed: onAdd,
            ),
          if (showActionButton)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GlassFormButton(
                compact: true,
                label: actionLabel ?? "Edit",
                icon: switch (actionLabel) {
                  "Save" || "Saving…" => Icons.check_rounded,
                  "Add" => Icons.add_rounded,
                  _ => Icons.edit_outlined,
                },
                tint: AppTheme.primaryColor(context),
                onPressed: onEditSave,
              ),
            ),
        ],
      ),

      body: Column(
        children: [
          ?status,
          Expanded(
            child:
                emptyState ??
                SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: wrapInCard
                      ? GlassSurface(
                          radius: BorderRadius.circular(18),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(children: fields),
                        )
                      : Column(children: fields),
                ),
          ),
        ],
      ),
    );
  }
}

class ProfileSaveStatus extends StatelessWidget {
  const ProfileSaveStatus({
    super.key,
    required this.message,
    required this.succeeded,
  });

  final String? message;
  final bool succeeded;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Semantics(
        liveRegion: true,
        child: Text(
          text,
          style: TextStyle(
            color: succeeded
                ? AppColor.kSuccessColor
                : Theme.of(context).colorScheme.error,
          ),
        ),
      ),
    );
  }
}
