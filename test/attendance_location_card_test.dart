import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/modules/attendance/services/office_geofence.dart';
import 'package:hrms_ys/app/modules/home/widgets/attendance_location_card.dart';
import 'package:hrms_ys/app/modules/home/widgets/home_attendance_card.dart';
import 'package:hrms_ys/app/shared/theme/app_color.dart';
import 'package:hrms_ys/app/shared/theme/app_theme.dart';
import 'package:hrms_ys/app/shared/widgets/glass_surface.dart';

import 'support/montserrat_fixture.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  setUpAll(() => mockMontserrat(messenger));
  tearDownAll(() => clearMockMontserrat(messenger));

  testWidgets('glass attendance action responds to taps only when enabled', (
    tester,
  ) async {
    var taps = 0;
    Future<void> showAction(VoidCallback? onPressed) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: GlassActionButton(
                label: 'Check-out',
                icon: const Icon(Icons.logout, size: 34),
                colors: const [AppColor.kPrimaryColor, AppColor.kErrorColor],
                onPressed: onPressed,
              ),
            ),
          ),
        ),
      ),
    );

    await showAction(() => taps++);
    final surface = tester.widget<GlassSurface>(find.byType(GlassSurface));
    expect(surface.frosted, isTrue);
    expect(surface.showRim, isFalse);
    expect((surface.fill! as LinearGradient).colors, [
      AppColor.kPrimaryColor.withValues(alpha: .82),
      AppColor.kErrorColor.withValues(alpha: .82),
    ]);
    final pulse = find
        .descendant(
          of: find.byType(GlassActionButton),
          matching: find.byType(ScaleTransition),
        )
        .first;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.widget<ScaleTransition>(pulse).scale.value, greaterThan(1));
    await tester.tap(find.text('Check-out'));
    expect(taps, 1);
    await showAction(null);
    expect(tester.widget<ScaleTransition>(pulse).scale.value, 1);
    await tester.tap(find.text('Check-out'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('location settings action fits on a narrow screen', (
    tester,
  ) async {
    var settingsOpened = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 280,
              child: MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
                child: AttendanceLocationCard(
                  message: 'Allow location access in Settings.',
                  address: '',
                  status: null,
                  onOpenSettings: () => settingsOpened = true,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Location Settings'));
    expect(settingsOpened, isTrue);
    final message = tester.widget<Text>(
      find.text('Allow location access in Settings.'),
    );
    expect(message.style?.fontFamily, contains('Montserrat'));
    expect(message.textAlign, TextAlign.center);
    expect(find.byType(HomeAttendanceCard), findsOneWidget);
    expect(find.text('Attendance location'), findsNothing);
    final cardCenter = tester.getCenter(find.byType(HomeAttendanceCard)).dx;
    expect(
      tester.getCenter(find.byType(OutlinedButton)).dx,
      closeTo(cardCenter, .01),
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.location_disabled_outlined)).color,
      AppColor.kErrorColor,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows progress, then verified location and address', (
    tester,
  ) async {
    Future<void> showCard(AttendanceLocationCard card) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: card),
      ),
    );

    await showCard(
      const AttendanceLocationCard(
        message: 'Within the office area',
        address: 'Example office address',
        status: OfficeLocationStatus.inside,
        isChecking: true,
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Checking location…'), findsOneWidget);
    expect(find.text('Example office address'), findsNothing);

    await showCard(
      const AttendanceLocationCard(
        message: 'Within the office area',
        address: 'Example office address',
        status: OfficeLocationStatus.inside,
        officeRadius: 40,
        reading: (distance: 35, recent: true),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Within the office area'), findsOneWidget);
    expect(find.text('Example office address'), findsOneWidget);
    expect(find.text('Est. 35 m · 40 m radius'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Open Location Settings'), findsNothing);
  });

  testWidgets('outside the office can refresh and shows the updated distance', (
    tester,
  ) async {
    Future<void> showCard(AttendanceLocationCard card) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: card),
      ),
    );
    var refreshed = false;
    await showCard(
      AttendanceLocationCard(
        message: 'Outside the office area',
        address: '',
        status: OfficeLocationStatus.outside,
        officeRadius: 40,
        reading: (distance: 72, recent: true),
        onRefreshLocation: () => refreshed = true,
      ),
    );
    expect(find.text('Est. 72 m · 40 m radius'), findsOneWidget);
    await tester.tap(find.text('Retry location'));
    expect(refreshed, isTrue);

    await showCard(
      const AttendanceLocationCard(
        message: 'Within the office area',
        address: '',
        status: OfficeLocationStatus.inside,
        officeRadius: 40,
        reading: (distance: 28, recent: true),
      ),
    );
    expect(find.text('Est. 28 m · 40 m radius'), findsOneWidget);
    expect(find.text('Est. 72 m · 40 m radius'), findsNothing);
    expect(find.text('Retry location'), findsNothing);
  });
}
