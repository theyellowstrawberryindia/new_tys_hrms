import '../../../shared/packages.dart';

class AppUpdateRibbon extends StatelessWidget {
  const AppUpdateRibbon({
    super.key,
    required this.onUpdate,
    required this.onDismiss,
  });

  final VoidCallback onUpdate;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.iconColor(context);
    return Material(
      color: AppTheme.cardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: AppColor.kPrimaryColor.withValues(alpha: .20)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 2),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'New version available',
                style: AppTheme.textStyle(
                  context: context,
                  size: 12,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: onUpdate,
              child: Text(
                'Update',
                style: AppTheme.textStyle(
                  context: context,
                  size: 12,
                  weight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              tooltip: 'Dismiss update notice',
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
