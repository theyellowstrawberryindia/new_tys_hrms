import '../../../shared/packages.dart';
import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/views/home_screen.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/common_bottom_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _scrollThreshold = 14.0;

  final _compactTabs = <int>{};
  double _scrollTravel = 0;

  bool _handleScroll(ScrollNotification notification, int tab) {
    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;

    if (notification is ScrollStartNotification ||
        notification is ScrollEndNotification) {
      _scrollTravel = 0;
      return false;
    }

    if (notification is! ScrollUpdateNotification ||
        notification.dragDetails == null ||
        metrics.maxScrollExtent <= metrics.minScrollExtent) {
      return false;
    }

    final rawDelta = notification.scrollDelta ?? 0;
    final current = metrics.pixels.clamp(
      metrics.minScrollExtent,
      metrics.maxScrollExtent,
    );
    final previous = (metrics.pixels - rawDelta).clamp(
      metrics.minScrollExtent,
      metrics.maxScrollExtent,
    );
    final delta = current - previous;
    if (delta == 0) return false;

    if (_scrollTravel.sign != delta.sign) _scrollTravel = 0;
    _scrollTravel += delta;
    final reachedTop = delta < 0 && current <= metrics.minScrollExtent;
    if (!reachedTop && _scrollTravel.abs() < _scrollThreshold) return false;

    final shouldCompact = delta > 0;
    if (_compactTabs.contains(tab) != shouldCompact) {
      setState(() {
        if (shouldCompact) {
          _compactTabs.add(tab);
        } else {
          _compactTabs.remove(tab);
        }
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      builder: (controller) {
        final tab = controller.selectedIndex;
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          resizeToAvoidBottomInset: false,
          extendBody: true,
          body: NotificationListener<ScrollNotification>(
            onNotification: (notification) => _handleScroll(notification, tab),
            child: IndexedStack(
              index: tab,
              children: [
                for (var index = 0; index < controller.screens.length; index++)
                  ScrollAppBarActivity(
                    active: index == tab,
                    child: controller.screens[index],
                  ),
              ],
            ),
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (controller.screens[tab] is HomeScreen &&
                  Get.isRegistered<HomeController>())
                GetBuilder<HomeController>(
                  builder: (home) {
                    final time = home.nineHourCompletionTime;
                    if (time == null) return const SizedBox.shrink();

                    final colors = Theme.of(context).colorScheme;
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
                      child: Material(
                        color: Color.alphaBlend(
                          colors.primary.withValues(alpha: .25),
                          colors.surface,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Text(
                            'Nine Hour complete · $time',
                            textAlign: TextAlign.center,
                            style: AppTheme.textStyle(
                              size: 13,
                              color: colors.onSurface,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              CommonBottomBar(compact: _compactTabs.contains(tab)),
            ],
          ),
        );
      },
    );
  }
}
