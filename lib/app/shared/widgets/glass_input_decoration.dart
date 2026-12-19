import '../packages.dart';

InputDecoration glassInputDecoration(
  BuildContext context, {
  required String hintText,
  bool readOnly = false,
}) {
  final colors = Theme.of(context).colorScheme;
  final accent = AppTheme.primaryColor(context);
  final outline = readOnly ? colors.outline : accent;

  OutlineInputBorder border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    hintText: hintText,
    hintStyle: AppTheme.textStyle(
      context: context,
      color: colors.onSurfaceVariant,
    ),
    errorStyle: AppTheme.textStyle(
      context: context,
      color: colors.error,
      size: 12,
    ),
    filled: true,
    fillColor: Color.alphaBlend(
      outline.withValues(alpha: readOnly ? .025 : .05),
      colors.surface,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: border(outline.withValues(alpha: readOnly ? .17 : .3)),
    enabledBorder: border(outline.withValues(alpha: readOnly ? .17 : .3)),
    disabledBorder: border(colors.outline.withValues(alpha: .2)),
    focusedBorder: border(outline.withValues(alpha: readOnly ? .35 : 1), 1.5),
    errorBorder: border(colors.error),
    focusedErrorBorder: border(colors.error, 1.5),
  );
}
