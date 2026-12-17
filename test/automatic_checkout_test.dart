import 'dart:io';

import 'package:dio/dio.dart';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hrms_ys/app/data/network/api_client.dart';
import 'package:hrms_ys/app/modules/attendance/services/automatic_checkout.dart';
import 'package:hrms_ys/app/modules/attendance/services/automatic_checkout_api.dart';
import 'package:hrms_ys/app/modules/attendance/services/office_geofence.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('checkout transport sends the original event and handles an existing checkout', () async {
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.method, 'POST');
          expect(request.path, endsWith('/user-attendance'));
          expect(Map.fromEntries((request.data as FormData).fields), {
            'action': 'checkout',
            'attendance_id': '15',
            'event_id': 'office-exit-42-15',
            'checkout_at': '2026-12-15T12:15:00.000Z',
            'confirmed_at': '2026-12-15T12:20:00.000Z',
            'source': 'office_exit',
          });
          handler.resolve(
            Response<Map<String, Object>>(
              requestOptions: request,
              data: {
                'success': true,
                'data': {'attendance_id': 15, 'outcome': 'already_checked_out'},
              },
            ),
          );
        },
      ),
    );
    final api = AutomaticCheckoutApi(client: ApiClient.withDio(dio));
    final result = await api.submit(
      AutomaticCheckoutEvent(
        session: (employeeId: 42, attendanceId: 15),
        exitedAt: DateTime.utc(2026, 12, 15, 12, 15),
        confirmedAt: DateTime.utc(2026, 12, 15, 12, 20),
      ),
    );
    expect(result, CheckoutSyncResult.alreadyCheckedOut);
  });

  test('check-in timestamps preserve hours and minutes in office time', () {
    final early = AutomaticCheckout.parseCheckIn('2026-12-15', '08:45')!;
    expect(
      early.add(AutomaticCheckout.requiredHours),
      DateTime.utc(2026, 12, 15, 12, 15),
    );
    final late = AutomaticCheckout.parseCheckIn('2026-12-15', '10:30:00')!;
    expect(
      late.add(AutomaticCheckout.requiredHours),
      DateTime.utc(2026, 12, 15, 14),
    );
    expect(AutomaticCheckout.parseCheckIn('2026-12-15', '00:00:00'), isNull);
    expect(AutomaticCheckout.parseCheckIn('2026-12-15', '25:01'), isNull);
  });

  test(
    'waits nine hours, cancels on return, and retries offline checkout',
    () async {
      final directory = await Directory.systemTemp.createTemp('checkout-test');
      addTearDown(() => directory.delete(recursive: true));
      const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        pathProvider,
        (_) async => directory.path,
      );
      addTearDown(() {
        binding.defaultBinaryMessenger.setMockMethodCallHandler(
          pathProvider,
          null,
        );
      });
      final storage = GetStorage('checkout-test', directory.path);
      final sent = <AutomaticCheckoutEvent>[];
      var online = false;
      Future<CheckoutSyncResult> submit(AutomaticCheckoutEvent event) async {
        sent.add(event);
        if (!online) throw const SocketException('Offline');
        return CheckoutSyncResult.alreadyCheckedOut;
      }

      final feature = AutomaticCheckout(submit: submit, storage: storage);
      const session = (employeeId: 42, attendanceId: 9);
      final checkedInAt = AutomaticCheckout.parseCheckIn(
        '2026-12-15',
        '08:27:00',
      )!;
      expect(checkedInAt, DateTime.utc(2026, 12, 15, 2, 57));
      const outside = OfficeLocationStatus.outside;
      Future<bool> sample(
        int hour,
        int minute,
        OfficeLocationStatus location,
      ) => feature.observe(
        session: session,
        checkedInAt: checkedInAt,
        location: location,
        sampledAt: DateTime.utc(2026, 12, 15, hour, minute),
      );

      bool reminderAt(int hour, int minute) => feature.shouldRemind(
        session: session,
        checkedInAt: checkedInAt,
        location: outside,
        sampledAt: DateTime.utc(2026, 12, 15, hour, minute),
      );
      expect(reminderAt(7, 32), isFalse);
      expect(reminderAt(8, 2), isTrue);
      expect(reminderAt(8, 3), isFalse);

      expect(await sample(7, 32, outside), isFalse); // 13:02 IST.
      expect(await sample(7, 47, outside), isFalse);
      expect(await sample(11, 56, outside), isFalse); // 17:26 IST.
      expect(await sample(11, 57, outside), isFalse); // 17:27 IST.
      expect(await sample(12, 1, OfficeLocationStatus.inside), isFalse);
      expect(await sample(12, 2, outside), isFalse);
      expect(await sample(12, 6, outside), isFalse);
      expect(await sample(12, 7, OfficeLocationStatus.uncertain), isFalse);
      expect(await sample(12, 8, outside), isTrue); // 17:38 IST.
      expect(feature.status(session), AutomaticCheckoutStatus.pending);
      expect(await feature.sync(42), isNull);
      expect(feature.status(session), AutomaticCheckoutStatus.pending);

      final restored = AutomaticCheckout(submit: submit, storage: storage);
      expect(await restored.sync(99), isNull);
      online = true;
      expect(await restored.sync(42), AutomaticCheckoutStatus.confirmed);
      expect(restored.status(session), AutomaticCheckoutStatus.confirmed);
      expect(await restored.sync(42), isNull);
      expect(sent.map((event) => event.id).toSet(), {'office-exit-42-9'});
      expect(sent.last.exitedAt, DateTime.utc(2026, 12, 15, 12, 2));

      const nextSession = (employeeId: 42, attendanceId: 10);
      final exit = DateTime.utc(2026, 12, 15, 13);
      final backgroundEvent = (observedAt: exit, outside: true);
      Future<bool> resumeAt(int minutes, OfficeLocationStatus location) =>
          restored.observe(
            session: nextSession,
            checkedInAt: checkedInAt,
            sampledAt: exit.add(Duration(minutes: minutes)),
            location: location,
            boundaryEvent: backgroundEvent,
          );

      expect(await resumeAt(5, OfficeLocationStatus.uncertain), isFalse);
      expect(await resumeAt(6, OfficeLocationStatus.inside), isFalse);
      expect(await resumeAt(7, outside), isFalse);
      expect(await resumeAt(12, outside), isTrue);
      expect(
        restored.recordedExit(nextSession),
        exit.add(const Duration(minutes: 7)),
      );

      const returnedSession = (employeeId: 44, attendanceId: 12);
      final reentry = (
        observedAt: exit.add(const Duration(minutes: 4)),
        outside: false,
      );
      expect(
        await restored.observe(
          session: returnedSession,
          checkedInAt: checkedInAt,
          sampledAt: exit.add(const Duration(minutes: 6)),
          location: OfficeLocationStatus.inside,
          boundaryEvent: reentry,
        ),
        isFalse,
      );
      expect(restored.exitDeadline(returnedSession), isNull);
      expect(restored.status(returnedSession), isNull);
      expect(await restored.sync(44), isNull);
      expect(sent.where((event) => event.session == returnedSession), isEmpty);

      const lockedSession = (employeeId: 43, attendanceId: 11);
      final confirmedAt = exit.add(const Duration(minutes: 6));
      expect(
        await restored.observe(
          session: lockedSession,
          checkedInAt: checkedInAt,
          sampledAt: confirmedAt,
          location: outside,
          boundaryEvent: backgroundEvent,
        ),
        isTrue,
      );
      expect(restored.recordedExit(lockedSession), exit);
      expect(await restored.sync(43), AutomaticCheckoutStatus.confirmed);
      expect(sent.last.confirmedAt, confirmedAt);
    },
  );
}
