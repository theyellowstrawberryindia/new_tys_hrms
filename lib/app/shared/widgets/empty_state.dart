import '../packages.dart';
import 'glass_surface.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.title = 'No Data',
    this.icon = Icons.inbox_outlined,
    this.onAdd,
    this.scrollable = false,
  });

  final String title;
  final IconData icon;
  final VoidCallback? onAdd;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassIconTile(
              size: 34,
              child: Icon(icon, color: AppTheme.iconColor(context), size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTheme.textStyle(
                context: context,
                size: 14,
                weight: FontWeight.w600,
              ),
            ),
            if (onAdd != null) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: onAdd,
                style: glassSecondaryButtonStyle(
                  context,
                  foreground: AppTheme.iconColor(context),
                ),
                child: const Text('Add'),
              ),
            ],
          ],
        ),
      ),
    );
    if (!scrollable) return content;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [SliverFillRemaining(hasScrollBody: false, child: content)],
    );
  }
}
