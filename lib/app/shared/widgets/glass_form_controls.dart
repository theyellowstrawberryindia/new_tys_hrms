import '../packages.dart';
import 'glass_surface.dart';

class GlassFormCloseButton extends StatelessWidget {
  const GlassFormCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Cancel',
      onPressed: () => Navigator.maybePop(context),
      icon: const GlassIconTile(
        size: 32,
        tint: AppColor.kErrorColor,
        child: Icon(Icons.close_rounded, color: AppColor.kErrorColor, size: 18),
      ),
    );
  }
}

class GlassFormButton extends StatelessWidget {
  const GlassFormButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tint,
    this.compact = false,
    this.filled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? tint;
  final bool compact;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(compact ? 16 : 20);
    final colors = Theme.of(context).colorScheme;

    final accent = tint ?? AppColor.kPrimaryColor;
    final enabled = onPressed != null;
    final useFill = enabled && filled && !compact;
    return SizedBox(
      width: compact ? null : double.infinity,
      child: GlassSurface(
        radius: radius,
        emphasized: enabled && !compact,
        tint: enabled ? accent : colors.outline,
        fill: useFill
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, .42, 1],
                colors: [
                  Color.alphaBlend(Colors.white24, accent),
                  accent,
                  Color.alphaBlend(Colors.black12, accent),
                ],
              )
            : null,
        child: TextButton.icon(
          onPressed: onPressed,
          icon: icon == null
              ? null
              : GlassIconTile(
                  size: compact ? 24 : 28,
                  tint: enabled ? accent : colors.outline,
                  child: Icon(
                    icon,
                    color: enabled
                        ? accent
                        : colors.onSurface.withValues(alpha: .38),
                    size: 17,
                  ),
                ),
          label: Text(label, textAlign: TextAlign.center),
          style: TextButton.styleFrom(
            minimumSize: Size(0, compact ? 44 : 50),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 16,
              vertical: compact ? 6 : 10,
            ),
            shape: RoundedRectangleBorder(borderRadius: radius),
            foregroundColor: useFill ? Colors.white : colors.onSurface,
            textStyle: AppTheme.textStyle(
              context: context,
              size: compact ? 12 : 16,
              weight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class GlassFormSubmitButton extends GlassFormButton {
  const GlassFormSubmitButton({
    super.key,
    required super.label,
    required VoidCallback super.onPressed,
  }) : super(
         icon: Icons.check_rounded,
         tint: AppColor.kSuccessColor,
         filled: false,
       );
}
