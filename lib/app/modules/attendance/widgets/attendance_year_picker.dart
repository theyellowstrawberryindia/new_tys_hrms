import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_dropdown.dart';

class AttendanceYearPicker extends StatelessWidget {
  const AttendanceYearPicker({
    super.key,
    required this.selectedYear,
    required this.onChanged,
  });

  final int selectedYear;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final firstYear = DateTime.now().year - 2;
    return GlassDropdown<int>(
      value: selectedYear,
      options: {
        for (var year = firstYear; year < firstYear + 5; year++) year: '$year',
        if (selectedYear < firstYear || selectedYear >= firstYear + 5)
          selectedYear: '$selectedYear',
      },
      icon: Icons.calendar_today_outlined,
      tooltip: 'Select attendance year',
      menuWidth: 148,
      onChanged: onChanged,
    );
  }
}
