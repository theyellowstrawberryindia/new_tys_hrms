/*
 *  Created by Yellow Strawberry LLP on 02/06/26, 12:37 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 02/06/26, 12:37 pm
 *
 */

import '../packages.dart';
import 'glass_surface.dart';
import 'glass_heading_text.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  final bool showBackButton;

  final VoidCallback? onBack;

  final Widget? action;

  final List<Widget>? actions;
  final Widget? leading;

  const CommonAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.onBack,
    this.action,
    this.actions,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      automaticallyImplyLeading: false,

      leading:
          leading ??
          (showBackButton
              ? IconButton(
                  onPressed: onBack ?? () => Get.back(),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const GlassIconTile(size: 34, child: BackButtonIcon()),
                )
              : null),
      title: GlassHeadingText(title, fontSize: 20),

      actions: actions ?? [action ?? const SizedBox(width: 50)],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
