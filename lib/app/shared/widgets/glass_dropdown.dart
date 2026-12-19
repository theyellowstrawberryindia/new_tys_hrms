import '../packages.dart';
import 'glass_menu.dart';
import 'glass_surface.dart';

class GlassDropdown<T> extends StatelessWidget {
  const GlassDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.icon,
    required this.tooltip,
    required this.onChanged,
    this.menuWidth = 220,
    this.expanded = false,
  });

  final T? value;
  final Map<T, String> options;
  final IconData icon;
  final String tooltip;
  final ValueChanged<T> onChanged;
  final double menuWidth;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.iconColor(context);
    final radius = BorderRadius.circular(14);
    return GlassMenu(
      width: menuWidth,
      anchorBuilder: (context, open) => Tooltip(
        message: tooltip,
        child: GlassSurface(
          radius: radius,
          child: TextButton(
            onPressed: options.isEmpty ? null : open,
            style: TextButton.styleFrom(
              minimumSize: Size(0, expanded ? 48 : 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 8),
              shape: RoundedRectangleBorder(borderRadius: radius),
            ),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              children: [
                Icon(icon, size: expanded ? 17 : 13, color: color),
                const SizedBox(width: 6),
                Flexible(
                  fit: expanded ? FlexFit.tight : FlexFit.loose,
                  child: Text(
                    options[value] ?? tooltip,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.textStyle(
                      context: context,
                      size: expanded ? 14 : 12,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.expand_more, size: 16, color: color),
              ],
            ),
          ),
        ),
      ),
      items: (context) => [
        for (final option in options.entries)
          GlassMenuItem(
            icon: icon,
            label: option.value,
            selected: option.key == value,
            onPressed: () => onChanged(option.key),
          ),
      ],
    );
  }
}
