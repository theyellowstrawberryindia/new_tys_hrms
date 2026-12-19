import '../packages.dart';

class GlassHeadingText extends StatelessWidget {
  const GlassHeadingText(
    this.text, {
    super.key,
    required this.fontSize,
    this.fontFeatures,
    this.maxLines = 1,
  });

  final String text;
  final double fontSize;
  final List<FontFeature>? fontFeatures;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final foreground = colors.onSurface;
    final accent = AppTheme.iconColor(context);
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(foreground, colors.primary, dark ? .10 : .24)!,
        foreground,
        Color.lerp(foreground, accent, dark ? .40 : .23)!,
        foreground,
      ],
      stops: const [0, .38, .68, 1],
    );

    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: gradient.createShader,
      child: Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style:
            AppTheme.textStyle(
              context: context,
              size: fontSize,
              weight: FontWeight.w700,
              color: foreground,
            ).copyWith(
              height: 1.12,
              fontFeatures: fontFeatures,
              shadows: [
                Shadow(
                  color: foreground.withValues(alpha: .18),
                  offset: Offset(0, fontSize / 21),
                  blurRadius: fontSize / 6,
                ),
              ],
            ),
      ),
    );
  }
}
