import '../../../data/models/current_user.dart';

class LeaveEligibility {
  static const probationMessage =
      'You can apply for leave once your probation ends.';

  static bool canApply(CurrentUser? user, {DateTime? now}) {
    final employment = user?.professionalDetails.firstOrNull;
    final confirmation = employment?.permanentConfirmDate;
    if (confirmation == null) return employment?.joiningDate == null;

    final today = now ?? DateTime.now();
    final confirmationDay = DateTime(
      confirmation.year,
      confirmation.month,
      confirmation.day,
    );
    return !DateTime(
      today.year,
      today.month,
      today.day,
    ).isBefore(confirmationDay);
  }
}
