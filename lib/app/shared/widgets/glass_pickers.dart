import '../packages.dart';

Color glassPopupColor(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  return Color.alphaBlend(
    colors.primary.withValues(
      alpha: .10 * AppTheme.yellowBackgroundOpacityScale,
    ),
    colors.surface,
  );
}

Future<DateTime?> showGlassDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    barrierColor: Colors.black.withValues(alpha: .22),
    builder: _glassPickerTheme,
  );
}

Future<TimeOfDay?> showGlassTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
}) {
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    barrierColor: Colors.black.withValues(alpha: .22),
    builder: _glassPickerTheme,
  );
}

Widget _glassPickerTheme(BuildContext context, Widget? child) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final surface = glassPopupColor(context);
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(26),
    side: BorderSide(color: colors.primary.withValues(alpha: .25)),
  );
  return Theme(
    data: theme.copyWith(
      datePickerTheme: theme.datePickerTheme.copyWith(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: shape,
      ),
      timePickerTheme: theme.timePickerTheme.copyWith(
        backgroundColor: surface,
        elevation: 0,
        shape: shape,
      ),
    ),
    child: child!,
  );
}
