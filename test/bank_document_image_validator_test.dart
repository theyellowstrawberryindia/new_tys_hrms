import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/modules/profile/services/bank_document_image_validator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('validates image bytes regardless of the file name', () async {
    final directory = await Directory.systemTemp.createTemp('bank-image-test-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/document.jpg');

    await file.writeAsString('This is not an image');
    expect(
      await BankDocumentImageValidator.validate(file),
      'This image could not be read. Choose another photo.',
    );

    await file.writeAsBytes([]);
    expect(
      await BankDocumentImageValidator.validate(file),
      'This image is empty. Choose another photo.',
    );

    await file.writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC',
      ),
    );
    expect(await BankDocumentImageValidator.validate(file), isNull);
  });
}
