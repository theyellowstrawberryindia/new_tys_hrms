import 'dart:math' as math;

import '../packages.dart';
import 'glass_surface.dart';

class GlassMenu extends StatelessWidget {
  const GlassMenu({
    super.key,
    required this.width,
    required this.anchorBuilder,
    required this.items,
    this.onOpen,
  });

  final double width;
  final Widget Function(BuildContext, VoidCallback) anchorBuilder;
  final List<Widget> Function(BuildContext) items;
  final VoidCallback? onOpen;
  static const _edgeInset = 12.0;
  static const _anchorGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final view = MediaQuery.of(context);
    final panelWidth = math.min(
      width,
      math.max(0.0, view.size.width - view.padding.horizontal - 2 * _edgeInset),
    );
    return MenuAnchor(
      consumeOutsideTap: true,
      onOpen: onOpen,
      useRootOverlay: true,
      clipBehavior: Clip.none,
      reservedPadding: const EdgeInsets.all(_edgeInset),
      alignmentOffset: const Offset(0, _anchorGap),
      style: const MenuStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(0),
      ),
      builder: (context, menu, _) => Builder(
        builder: (anchorContext) => anchorBuilder(anchorContext, () {
          if (menu.isOpen) {
            menu.close();
            return;
          }
          final anchorBox = anchorContext.findRenderObject() as RenderBox;
          final overlay = Overlay.of(anchorContext, rootOverlay: true);
          final overlayBox = overlay.context.findRenderObject() as RenderBox;
          final origin = anchorBox.localToGlobal(
            Offset.zero,
            ancestor: overlayBox,
          );
          final bounds = MediaQuery.paddingOf(overlay.context);
          final leading = bounds.left + _edgeInset;
          final trailing = overlayBox.size.width - bounds.right - _edgeInset;
          final desiredLeft =
              Directionality.of(anchorContext) == TextDirection.ltr
              ? origin.dx + anchorBox.size.width - panelWidth
              : origin.dx;
          final left = desiredLeft.clamp(
            leading,
            (trailing - panelWidth).clamp(leading, double.infinity),
          );
          menu.open(
            position: Offset(
              left - origin.dx,
              anchorBox.size.height + _anchorGap,
            ),
          );
        }),
      ),
      menuChildren: [
        SizedBox(
          width: panelWidth,
          child: GlassSurface(
            frosted: true,
            subtleShadow: true,
            radius: const BorderRadius.all(Radius.circular(16)),
            padding: const EdgeInsets.all(5),
            child: Builder(
              builder: (context) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class GlassMenuItem extends StatelessWidget {
  const GlassMenuItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected ? true : null,
      child: MenuItemButton(
        onPressed: onPressed,
        leadingIcon: GlassIconTile(
          size: 28,
          child: Icon(icon, size: 15, color: AppTheme.iconColor(context)),
        ),
        trailingIcon: selected
            ? Icon(
                Icons.check_rounded,
                color: AppTheme.iconColor(context),
                size: 17,
              )
            : null,
        style: MenuItemButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: selected
              ? colors.primary.withValues(alpha: .12)
              : null,
          textStyle: AppTheme.textStyle(
            context: context,
            size: 13,
            weight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
