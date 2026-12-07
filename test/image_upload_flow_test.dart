import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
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
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      success.complete('done');
      expect(await result, 'done');
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);

      final failure = Completer<String>();
      final error = expectLater(start(failure), throwsStateError);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      failure.completeError(StateError('Upload failed'));
      await error;
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Upload screen'), findsOneWidget);
    },
  );
}
