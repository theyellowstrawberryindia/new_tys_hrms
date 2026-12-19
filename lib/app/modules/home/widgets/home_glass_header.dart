import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_heading_text.dart';

class HomeGlassHeader extends StatelessWidget {
  const HomeGlassHeader({
    super.key,
    required this.name,
    required this.designation,
    required this.time,
    required this.date,
  });

  final String name;
  final String designation;
  final String time;
  final String date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final accent = AppTheme.iconColor(context);
    final heading =
        AppTheme.textStyle(
          context: context,
          size: 24,
          weight: FontWeight.w700,
          color: colors.onSurface,
        ).copyWith(
          shadows: [
            Shadow(
              color: colors.primary.withValues(alpha: dark ? .24 : .16),
              blurRadius: 10,
            ),
          ],
        );
    final secondary = AppTheme.textStyle(
      context: context,
      size: 13,
      weight: FontWeight.w600,
      color: colors.onSurfaceVariant,
    );

    return Column(
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Welcome, ',
                style: heading.copyWith(color: accent),
              ),
              TextSpan(text: name),
            ],
          ),
          textAlign: TextAlign.center,
          style: heading,
        ),
        if (designation.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(designation, textAlign: TextAlign.center, style: secondary),
        ],
        const SizedBox(height: 24),
        Text(date, textAlign: TextAlign.center, style: secondary),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: GlassHeadingText(
            time,
            fontSize: 42,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
