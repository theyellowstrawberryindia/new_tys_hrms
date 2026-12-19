import '../packages.dart';
import 'glass_surface.dart';

/// Keeps each tab mounted while allowing its toolbar to reset on tab entry.
class ScrollAppBarActivity extends InheritedWidget {
  const ScrollAppBarActivity({
    super.key,
    required this.active,
    required super.child,
  });

  final bool active;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ScrollAppBarActivity>()
          ?.active ??
      true;

  @override
  bool updateShouldNotify(ScrollAppBarActivity oldWidget) =>
      active != oldWidget.active;
}

class ScrollAwareAppBarScaffold extends StatefulWidget {
  const ScrollAwareAppBarScaffold({
    super.key,
    required this.appBar,
    required this.body,
    this.scrollPage,
    this.glassHeader = false,
    this.hideOnScroll = true,
  });

  final PreferredSizeWidget appBar;
  final Widget body;
  final Object? scrollPage;
  final bool glassHeader;
  final bool hideOnScroll;

  @override
  State<ScrollAwareAppBarScaffold> createState() =>
      _ScrollAwareAppBarScaffoldState();
}

class _ScrollAwareAppBarScaffoldState extends State<ScrollAwareAppBarScaffold> {
  static const _threshold = 12.0;
  bool _visible = true;
  bool _active = true;
  double _travel = 0;
  BuildContext? _scrollSource;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = ScrollAppBarActivity.of(context);
    if (active != _active) _reset();
    _active = active;
  }

  @override
  void didUpdateWidget(ScrollAwareAppBarScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scrollPage != oldWidget.scrollPage) _reset();
  }

  void _reset() {
    _visible = true;
    _travel = 0;
    _scrollSource = null;
  }

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (!widget.hideOnScroll || !_active || metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification is ScrollStartNotification ||
        notification is ScrollEndNotification) {
      _travel = 0;
      return false;
    }
    if (notification is! ScrollUpdateNotification) return false;

    final offset = metrics.pixels.clamp(
      metrics.minScrollExtent,
      metrics.maxScrollExtent,
    );
    if (offset <= metrics.minScrollExtent && !_visible) {
      setState(_reset);
      return false;
    }
    if (notification.dragDetails == null) return false;

    final previous = (metrics.pixels - (notification.scrollDelta ?? 0)).clamp(
      metrics.minScrollExtent,
      metrics.maxScrollExtent,
    );
    final delta = offset - previous;
    if (delta == 0) return false;
    if (_travel.sign != delta.sign) _travel = 0;
    _travel += delta;
    if (_travel.abs() < _threshold) return false;

    final show = delta < 0;
    if (!show &&
        metrics.maxScrollExtent - metrics.minScrollExtent <=
            widget.appBar.preferredSize.height) {
      return false;
    }
    _scrollSource = notification.context;
    if (show != _visible) setState(() => _visible = show);
    return false;
  }

  bool _onMetricsChanged(ScrollMetricsNotification notification) {
    final metrics = notification.metrics;
    if (_active &&
        !_visible &&
        notification.context == _scrollSource &&
        metrics.maxScrollExtent <= metrics.minScrollExtent) {
      setState(_reset);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appBarTheme = AppBarTheme.of(context);
    final background = appBarTheme.backgroundColor ?? theme.colorScheme.surface;
    final overlayStyle =
        appBarTheme.systemOverlayStyle ??
        (ThemeData.estimateBrightnessForColor(background) == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark);

    final header = SafeArea(
      bottom: false,
      child: ClipRect(
        child: AnimatedAlign(
          alignment: Alignment.bottomCenter,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 210),
          curve: Curves.easeOutCubic,
          heightFactor: _visible ? 1 : 0,
          child: IgnorePointer(
            ignoring: !_visible,
            child: ExcludeSemantics(
              excluding: !_visible,
              child: SizedBox(
                height: widget.appBar.preferredSize.height,
                width: double.infinity,
                child: widget.glassHeader
                    ? AppBarTheme(
                        data: appBarTheme.copyWith(
                          backgroundColor: Colors.transparent,
                          surfaceTintColor: Colors.transparent,
                        ),
                        child: widget.appBar,
                      )
                    : widget.appBar,
              ),
            ),
          ),
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        body: Column(
          children: [
            if (widget.glassHeader)
              GlassSurface(
                radius: BorderRadius.zero,
                showRim: false,
                child: header,
              )
            else
              ColoredBox(color: background, child: header),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: NotificationListener<ScrollMetricsNotification>(
                  onNotification: _onMetricsChanged,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: widget.body,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
