import 'dart:async';
import 'dart:ui' show ImageFilter;

import '../packages.dart';

/// A tinted surface for cards and toolbars. The finish uses paint, so it can be
/// reused in scrolling content without a separate backdrop blur for each card.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = const BorderRadius.all(Radius.circular(22)),
    this.tint,
    this.emphasized = false,
    this.frosted = false,
    this.showRim = true,
    this.subtleShadow = false,
    this.fill,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;
  final Color? tint;
  final bool emphasized;
  final bool frosted;
  final bool showRim;
  final bool subtleShadow;
  final Gradient? fill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = theme.colorScheme.surface;
    final accent = tint ?? theme.colorScheme.primary;
    final backgroundScale =
        accent == theme.colorScheme.primary || accent == Colors.amber
        ? AppTheme.yellowBackgroundOpacityScale
        : 1.0;

    final panel = Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient:
              fill ??
              LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0, .33, 1],
                colors: [
                  (dark ? surface : Colors.white).withValues(
                    alpha: frosted ? .88 : 1,
                  ),
                  Color.alphaBlend(
                    accent.withValues(
                      alpha: (emphasized ? .20 : .10) * backgroundScale,
                    ),
                    surface,
                  ).withValues(alpha: frosted ? .69 : 1),
                  Color.alphaBlend(
                    accent.withValues(
                      alpha: (emphasized ? .32 : .15) * backgroundScale,
                    ),
                    surface,
                  ).withValues(alpha: frosted ? .86 : 1),
                ],
              ),
          border: showRim
              ? Border.all(
                  color: accent.withValues(alpha: emphasized ? .40 : .22),
                )
              : null,
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
    if (!frosted) return panel;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: subtleShadow
                ? Colors.black.withValues(alpha: dark ? .26 : .14)
                : accent.withValues(alpha: dark ? .12 : .16),
            blurRadius: subtleShadow ? 9 : 24,
            offset: Offset(0, subtleShadow ? 3 : 8),
            blurStyle: subtleShadow ? BlurStyle.outer : BlurStyle.normal,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: CustomPaint(
            foregroundPainter: showRim ? _GlassRim(radius, dark: dark) : null,
            child: panel,
          ),
        ),
      ),
    );
  }
}

class _GlassRim extends CustomPainter {
  const _GlassRim(this.radius, {required this.dark});

  final BorderRadius radius;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 4 || size.height < 4) return;
    final bounds = Offset.zero & size;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0, .38, .70, 1],
        colors: [
          Colors.white.withValues(alpha: dark ? .56 : .98),
          Colors.white.withValues(alpha: dark ? .18 : .68),
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: dark ? .19 : .62),
        ],
      ).createShader(bounds);
    canvas.drawRRect(radius.toRRect(bounds).deflate(1.5), stroke);
  }

  @override
  bool shouldRepaint(_GlassRim oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.dark != dark;
}

class GlassIconTile extends StatelessWidget {
  const GlassIconTile({
    super.key,
    required this.child,
    this.size = 36,
    this.tint,
  });

  final Widget child;
  final double size;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: GlassSurface(
        tint: tint,
        radius: BorderRadius.circular(size * .35),
        emphasized: true,
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(color: colors.onSurface),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlassActionButton extends StatefulWidget {
  const GlassActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.colors,
    required this.onPressed,
  });

  final String label;
  final Widget icon;
  final List<Color> colors;
  final VoidCallback? onPressed;

  @override
  State<GlassActionButton> createState() => _GlassActionButtonState();
}

class _GlassActionButtonState extends State<GlassActionButton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..addStatusListener(_onPulseStatus);
  late final _pulseScale = _pulse.drive(
    Tween(
      begin: 1.0,
      end: 1.06,
    ).chain(CurveTween(curve: Curves.easeInOutCubic)),
  );
  Timer? _pulsePause;
  bool _reduceMotion = false;
  bool _pressed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncPulse();
  }

  @override
  void didUpdateWidget(GlassActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.onPressed == null) != (oldWidget.onPressed == null)) {
      _syncPulse();
    }
  }

  bool get _shouldPulse => !_reduceMotion && widget.onPressed != null;

  void _syncPulse() {
    if (!_shouldPulse) {
      _pulsePause?.cancel();
      _pulsePause = null;
      _pulse.reset();
      _pressed = false;
    } else if (!_pulse.isAnimating && _pulsePause == null) {
      _pulse.forward();
    }
  }

  void _onPulseStatus(AnimationStatus status) {
    if (!_shouldPulse) return;
    if (status == AnimationStatus.completed) {
      _pulse.reverse();
    } else if (status == AnimationStatus.dismissed) {
      _pulsePause = Timer(const Duration(milliseconds: 2500), () {
        _pulsePause = null;
        if (_shouldPulse) _pulse.forward();
      });
    }
  }

  @override
  void dispose() {
    _pulsePause?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.colors.first;
    const radius = BorderRadius.all(Radius.circular(96));

    return ScaleTransition(
      scale: _pulseScale,
      child: AnimatedScale(
        scale: !_reduceMotion && _pressed ? .92 : 1,
        duration: _reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        child: SizedBox.square(
          dimension: 184,
          child: GlassSurface(
            radius: radius,
            tint: accent,
            emphasized: true,
            frosted: true,
            showRim: false,
            fill: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.colors
                  .map((color) => color.withValues(alpha: .82))
                  .toList(),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              splashFactory: NoSplash.splashFactory,
              onHighlightChanged: (pressed) {
                if (_pressed != pressed) setState(() => _pressed = pressed);
              },
              onTap: widget.onPressed,
              child: Ink(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-.62, -.95),
                    radius: 1.18,
                    stops: const [0, .38, 1],
                    colors: [
                      Colors.white.withValues(alpha: .44),
                      Colors.white.withValues(alpha: .16),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    widget.icon,
                    const SizedBox(height: 12),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppTheme.textStyle(
                                context: context,
                                size: 18,
                                weight: FontWeight.w700,
                                color: Colors.white,
                              ).copyWith(
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: .42),
                                    offset: const Offset(0, 1),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

ButtonStyle glassSecondaryButtonStyle(
  BuildContext context, {
  Color? foreground,
}) {
  final scheme = Theme.of(context).colorScheme;
  return OutlinedButton.styleFrom(
    backgroundColor: Color.alphaBlend(
      scheme.primary.withValues(alpha: .08),
      scheme.surface,
    ),
    foregroundColor: foreground ?? scheme.onSurface,
    side: BorderSide(color: scheme.primary.withValues(alpha: .45)),
    shape: const StadiumBorder(),
    textStyle: AppTheme.textStyle(
      context: context,
      size: 12,
      weight: FontWeight.w700,
    ),
  );
}
