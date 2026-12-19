import '../packages.dart';
import 'glass_dialog.dart';
import 'glass_form_controls.dart';

class CommonConfirmationDialog {
  static Future<bool> show({
    required String title,
    required String message,
    String? description,
    String positiveText = "Yes",
    String negativeText = "Cancel",
    Color? positiveColor,
    VoidCallback? onConfirm,
  }) async {
    final result = await GlassDialog.show<bool>(
      GlassDialog(
        child: Builder(
          builder: (context) {
            final colors = Theme.of(context).colorScheme;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(
                    context: context,
                    size: 22,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTheme.textStyle(context: context, size: 16),
                ),
                if (description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: AppTheme.textStyle(
                      context: context,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                GlassFormButton(
                  label: positiveText,
                  tint: positiveColor,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: 8),
                GlassFormButton(
                  label: negativeText,
                  filled: false,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            );
          },
        ),
      ),
      barrierDismissible: false,
    );
    if (result == true) onConfirm?.call();
    return result ?? false;
  }
}
