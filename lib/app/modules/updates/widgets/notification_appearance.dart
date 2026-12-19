import '../../../shared/packages.dart';

class NotificationAppearance {
  const NotificationAppearance(this.title, this.icon, this.color);

  final String title;
  final IconData icon;
  final Color color;

  static NotificationAppearance forLabel(String? label) => switch (label) {
    'LV' => const NotificationAppearance(
      'Leave',
      Icons.arrow_outward_rounded,
      Colors.green,
    ),
    'RG' => const NotificationAppearance(
      'Regularization',
      Icons.refresh_outlined,
      Colors.blueAccent,
    ),
    'RM' => const NotificationAppearance(
      'Reimbursement',
      Icons.receipt_long_outlined,
      AppColor.kPrimaryColor,
    ),
    'BD' => const NotificationAppearance(
      'Birthday Reminder',
      Icons.cake_outlined,
      Colors.deepPurpleAccent,
    ),
    'HD' => const NotificationAppearance(
      'Holiday Reminder',
      Icons.calendar_month_rounded,
      AppColor.kPrimaryColor,
    ),
    _ => const NotificationAppearance(
      'Notification',
      Icons.notifications_none,
      AppColor.kPrimaryColor,
    ),
  };
}
