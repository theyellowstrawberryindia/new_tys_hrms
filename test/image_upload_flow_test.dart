import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hrms_ys/app/shared/loader/loader.dart';
import 'package:hrms_ys/app/shared/services/image_upload_flow.dart';

void main() {
  testWidgets(
    'the image loader stays visible until processing succeeds or fails',
    (tester) async {
      Future<String> start(Completer<String> work) =>
          ImageUploadFlow.withLoader(() => work.future);

      await tester.pumpWidget(
        const GetMaterialApp(home: Scaffold(body: Text('Upload screen'))),
      );

      final success = Completer<String>();
      final result = start(success);
      await tester.pump();
      expect(find.byType(AppLoadingIndicator), findsOneWidget);
      final ring = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(ring.value, isNull);
      expect(find.byType(Image), findsOneWidget);
      success.complete('done');
      expect(await result, 'done');
      await tester.pumpAndSettle();
      expect(find.byType(AppLoadingIndicator), findsNothing);

      final failure = Completer<String>();
      final error = expectLater(start(failure), throwsStateError);
      await tester.pump();
      expect(find.byType(AppLoadingIndicator), findsOneWidget);
      failure.completeError(StateError('Upload failed'));
      await error;
      await tester.pumpAndSettle();
      expect(find.byType(AppLoadingIndicator), findsNothing);
      expect(find.text('Upload screen'), findsOneWidget);
    },
  );
}
