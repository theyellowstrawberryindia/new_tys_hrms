import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/data/models/current_user.dart';
import 'package:hrms_ys/app/modules/leave/services/leave_eligibility.dart';

void main() {
  final today = DateTime(2026, 12, 4);

  CurrentUser employee({String? joining, String? confirmation}) =>
      CurrentUser.fromJson({
        'professionalDetails': [
          {'joining_date': joining, 'permanent_confirm_date': confirmation},
        ],
      });

  test('employees awaiting confirmation cannot apply for leave', () {
    expect(
      LeaveEligibility.canApply(
        employee(joining: '2026-11-01', confirmation: '2027-02-01'),
        now: today,
      ),
      isFalse,
    );
    expect(
      LeaveEligibility.canApply(employee(joining: '2026-11-01'), now: today),
      isFalse,
    );
  });

  test('leave becomes available on the confirmation date', () {
    for (final date in ['2026-12-03', '2026-12-04T18:00:00Z']) {
      expect(
        LeaveEligibility.canApply(employee(confirmation: date), now: today),
        isTrue,
      );
    }
  });

  test('legacy records without employment dates retain leave access', () {
    expect(LeaveEligibility.canApply(employee(), now: today), isTrue);
    expect(
      LeaveEligibility.canApply(CurrentUser.fromJson({}), now: today),
      isTrue,
    );
  });
}
