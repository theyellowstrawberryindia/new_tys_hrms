import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/core/configs/app_configs.dart';
import 'package:hrms_ys/app/modules/updates/controllers/update_controller.dart';
import 'package:hrms_ys/app/modules/updates/data/models/holiday_model.dart';
import 'package:hrms_ys/app/modules/updates/data/models/update_item_model.dart';
import 'package:hrms_ys/app/modules/updates/views/approval_detail_screen.dart';
import 'package:hrms_ys/app/modules/updates/views/notification_screen.dart';
import 'package:hrms_ys/app/modules/updates/views/update_screen.dart';
import 'package:hrms_ys/app/modules/updates/widgets/holiday_artwork.dart';
import 'package:hrms_ys/app/modules/updates/widgets/holiday_thumbnail.dart';
import 'package:hrms_ys/app/shared/packages.dart';
import 'package:hrms_ys/app/shared/widgets/glass_surface.dart';

import 'support/montserrat_fixture.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late Directory storageDirectory;
  setUpAll(() async {
    mockMontserrat(messenger);
    storageDirectory = await Directory.systemTemp.createTemp('updates-layout-');
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => storageDirectory.path,
    );
    await File('${storageDirectory.path}/${AppConfig.appStorageName}.gs')
        .writeAsString('{}');
    await GetStorage(
      AppConfig.appStorageName,
      storageDirectory.path,
    ).initStorage;
  });
  tearDownAll(() async {
    clearMockMontserrat(messenger);
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      null,
    );
    await storageDirectory.delete(recursive: true);
  });
  tearDown(Get.reset);

  test('holiday artwork matches curated names and common variants', () {
    final diwali = HolidayArtwork.forName('Diwali');
    expect(HolidayArtwork.forName(' Deepavali (2026) '), same(diwali));
    expect(HolidayArtwork.forName('Ganesh Chaturthi Holiday'), isNotNull);
    expect(HolidayArtwork.forName('Eid-ul-Fitr'), isNotNull);
    expect(
      HolidayArtwork.forName('Independence Day'),
      same(HolidayArtwork.forName('Republic Day')),
    );
    expect(HolidayArtwork.forName('Office Foundation Day'), isNull);
  });

  testWidgets(
    'holiday thumbnails keep the original icon for missing and failed images',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                HolidayThumbnail(holidayName: 'Office Foundation Day'),
                HolidayThumbnail(holidayName: 'Diwali'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final thumbnails = find.byType(HolidayThumbnail);
      expect(tester.getSize(thumbnails.first), const Size.square(64));
      expect(tester.getSize(thumbnails.last), const Size.square(64));
      expect(find.byType(GlassIconTile), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Updates tabs use glass icons and retain the list colors and text',
    (tester) async {
      final controller = Get.put(UpdateController());
      controller.approvalList = [
        UpdateItem(
          label: 'LV',
          reason: 'Family event',
          status: 'Approved',
          createdAt: '2026-12-18',
        ),
      ];
      controller.holidayList = [
        HolidayData.fromJson({
          'holiday_name': 'Christmas',
          'holiday_date': '2026-12-25',
        }),
      ];
      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.light(), home: const UpdateScreen()),
      );
      final tabs = find.byType(UpdateScreen);
      expect(
        find.descendant(of: tabs, matching: find.byType(GlassIconTile)),
        findsAtLeastNWidgets(3),
      );
      expect(find.text('Family event'), findsOneWidget);
      final status = tester.widget<Text>(find.text('Approved'));
      expect(status.style?.color, AppColor.kSuccessColor);

      await tester.tap(find.text('HOLIDAY'));
      await tester.pumpAndSettle();
      expect(controller.selectedTab, 1);
      expect(find.text('Christmas'), findsOneWidget);
      expect(find.text('Dec 25, 2026'), findsOneWidget);
      final image = tester.getRect(find.byType(HolidayThumbnail));
      final holiday = tester.getRect(find.text('Christmas'));
      final date = tester.getRect(find.text('Dec 25, 2026'));
      final weekday = tester.getRect(find.text('Friday'));
      expect(holiday.left, greaterThan(image.right));
      expect(date.left, greaterThan(holiday.left));
      expect(weekday.right, closeTo(date.right, 1));
      expect(
        tester.widget<Text>(find.text('HOLIDAY')).style?.color,
        AppColor.kPrimaryColor,
      );
    },
  );

  testWidgets('empty notifications can still be pulled to refresh', (
    tester,
  ) async {
    Get.put(UpdateController());
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark(),
        home: const NotificationScreen(showAppBar: true),
      ),
    );

    expect(find.text('No notifications'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
    final list = tester.widget<CustomScrollView>(find.byType(CustomScrollView));
    expect(list.physics, isA<AlwaysScrollableScrollPhysics>());
  });

  testWidgets('notification and its details share the original category tint', (
    tester,
  ) async {
    Get.put(UpdateController()).notificationList = [
      UpdateItem(
        label: 'BD',
        reason: 'Wish your teammate a happy birthday.',
        createdAt: '2026-12-18',
      ),
    ];
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const NotificationScreen(showAppBar: true),
      ),
    );

    final rowIcon = tester.widget<Icon>(find.byIcon(Icons.cake_outlined));
    expect(rowIcon.color, Colors.deepPurpleAccent);
    await tester.tap(find.text('Birthday Reminder'));
    await tester.pumpAndSettle();

    expect(find.text('Birthday Reminder'), findsOneWidget);
    expect(find.text('Wish your teammate a happy birthday.'), findsOneWidget);
    expect(find.text('Activity'), findsNothing);
    final detailIcon = tester.widget<Icon>(find.byIcon(Icons.cake_outlined));
    expect(detailIcon.color, rowIcon.color);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reimbursement details use the amount and expense from the item',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: ApprovalDetailScreen(
            item: UpdateItem(
              label: 'RM',
              totalAmt: '450',
              expenseItem: 'Travel',
              reason: 'Office visit',
              status: 'approved',
            ),
          ),
        ),
      );

      expect(find.text('₹ 450'), findsOneWidget);
      expect(find.text('Travel'), findsOneWidget);
      expect(find.text('Approved by Manager'), findsOneWidget);
      expect(find.byType(GlassSurface), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}
