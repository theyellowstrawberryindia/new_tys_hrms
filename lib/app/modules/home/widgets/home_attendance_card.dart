import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_surface.dart';

class HomeAttendanceCard extends StatelessWidget {
  const HomeAttendanceCard({
    super.key,
    required this.child,
    this.onTap,
    this.tint,
  });

  static const borderRadius = BorderRadius.all(Radius.circular(22));

  final Widget child;
  final VoidCallback? onTap;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      radius: borderRadius,
      frosted: true,
      tint: tint,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}
