import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/modules/attendance/controllers/attendance_controller.dart';
import 'package:hrms_ys/app/modules/attendance/data/models/attendance_list.dart';
import 'package:hrms_ys/app/modules/attendance/widgets/attendance_list_item.dart';
import 'package:hrms_ys/app/modules/attendance/widgets/attendance_summary_card.dart';
import 'package:hrms_ys/app/modules/attendance/widgets/attendance_year_picker.dart';
import 'package:hrms_ys/app/modules/attendance/widgets/common_attendance_action_menu.dart';
import 'package:hrms_ys/app/shared/packages.dart';
import 'package:hrms_ys/app/shared/widgets/glass_form_controls.dart';
import 'package:hrms_ys/app/shared/widgets/glass_dropdown.dart';
import 'package:hrms_ys/app/shared/widgets/glass_menu.dart';
import 'package:hrms_ys/app/shared/widgets/glass_surface.dart';

import 'support/montserrat_fixture.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  setUpAll(() => mockMontserrat(messenger));
  tearDownAll(() => clearMockMontserrat(messenger));

  testWidgets('glass year picker shows icons and selects an earlier year', (
    tester,
  ) async {
    final currentYear = DateTime.now().year;
    var selected = currentYear;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          appBar: AppBar(
            actions: [
              AttendanceYearPicker(
                selectedYear: currentYear,
                onChanged: (year) => selected = year,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('$currentYear'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    final option = find.widgetWithText(MenuItemButton, '${currentYear - 1}');
    expect(option, findsOneWidget);
    final surface = find.ancestor(
      of: option,
      matching: find.byType(GlassSurface),
    );
    expect(tester.widget<GlassSurface>(surface).subtleShadow, isTrue);
    final trigger = tester.getRect(find.byTooltip('Select attendance year'));
    final popup = tester.getRect(surface);
    final screenRight =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(popup.right, closeTo(trigger.right.clamp(0.0, screenRight - 12), 1));
    expect(popup.top, closeTo(trigger.bottom + 6, 1));
    expect(
      find.descendant(
        of: option,
        matching: find.byIcon(Icons.calendar_today_outlined),
      ),
      findsOneWidget,
    );
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(selected, currentYear - 1);
    expect(option, findsNothing);
  });

  testWidgets('expanded glass dropdown selects an option from a narrow form', (
    tester,
  ) async {
    var selected = 'Select';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 160,
              child: StatefulBuilder(
                builder: (context, setState) => GlassDropdown<String>(
                  value: selected,
                  options: const {'Select': 'Select', 'Halfday': 'Half Day'},
                  icon: Icons.event_note_outlined,
                  tooltip: 'Select regularization type',
                  expanded: true,
                  onChanged: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Select regularization type'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Half Day'));
    await tester.pumpAndSettle();
    expect(selected, 'Halfday');
    expect(find.text('Half Day'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('glass form controls submit and close independently', (
    tester,
  ) async {
    var submissions = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              child: const Text('Open form'),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    appBar: AppBar(leading: const GlassFormCloseButton()),
                    body: GlassFormSubmitButton(
                      label: 'Submit',
                      onPressed: () => submissions++,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open form'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    expect(submissions, 1);
    await tester.tap(find.byTooltip('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Open form'), findsOneWidget);
    expect(submissions, 1);
  });

  testWidgets('attendance action menu shows icons and calls each action', (
    tester,
  ) async {
    var action = '';
    var opens = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.centerRight,
            child: CommonAttendanceActionMenu(
              onRegularize: () => action = 'regularise',
              onApplyLeave: () => action = 'leave',
              onMenuOpen: () => opens++,
            ),
          ),
        ),
      ),
    );
    final trigger = find.byTooltip('Show menu');
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.edit_calendar_outlined), findsOneWidget);
    expect(find.byIcon(Icons.event_available_outlined), findsOneWidget);
    final regularise = find.widgetWithText(MenuItemButton, 'Regularise');
    final popup = tester.getRect(
      find.ancestor(of: regularise, matching: find.byType(GlassSurface)),
    );
    final anchor = tester.getRect(find.byType(GlassMenu));
    final screenRight =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(popup.right, closeTo(anchor.right.clamp(0.0, screenRight - 12), 1));
    expect(popup.top, closeTo(anchor.bottom + 6, 1));
    await tester.tap(find.text('Regularise'));
    await tester.pumpAndSettle();
    expect(action, 'regularise');

    await tester.tap(trigger);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply for Leave'));
    await tester.pumpAndSettle();
    expect(action, 'leave');
    expect(opens, 2);
    expect(find.text('Apply for Leave'), findsNothing);
  });

  testWidgets('attendance dates keep the status tint on a glass tile', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: AttendanceListItem(
              date: '18',
              day: 'Fri',
              inTime: '09:00',
              outTime: '18:00',
              totalHours: '09:00',
              attendanceStatus: 'Present',
              holiday: '',
              statusColor: AppColor.kSuccessColor,
              attendanceData: AttendanceData.fromJson({}),
            ),
          ),
        ),
      ),
    );

    final tile = find.byKey(const ValueKey('attendance date glass'));
    expect(tester.widget<GlassSurface>(tile).tint, AppColor.kSuccessColor);
    expect(
      find.descendant(of: tile, matching: find.text('18')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile, matching: find.text('Fri')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('attendance filters wrap and stay tappable at large text sizes', (
    tester,
  ) async {
    final controller = AttendanceController();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 280,
              child: MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
                child: AttendanceSummaryCard(controller: controller),
              ),
            ),
          ),
        ),
      ),
    );

    final present = tester.getTopLeft(find.text('Present'));
    final halfDay = tester.getTopLeft(find.text('Half day'));
    expect(halfDay.dy, greaterThan(present.dy));
    await tester.tap(find.text('Late'));
    expect(controller.selectedFilter, AttendanceFilter.late);
    expect(tester.takeException(), isNull);
  });
}
