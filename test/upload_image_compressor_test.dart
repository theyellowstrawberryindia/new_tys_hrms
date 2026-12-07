import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/shared/services/upload_image_compressor.dart';
import 'package:image/image.dart' as img;

void main() {
  test('keeps small documents and caps larger images at 1 MB', () async {
    final directory = await Directory.systemTemp.createTemp('bank-image-test-');
    addTearDown(() => directory.delete(recursive: true));

    final small = img.Image(width: 64, height: 48);
    final original = await File(
      '${directory.path}/small.png',
    ).writeAsBytes(img.encodePng(small));
    expect(await UploadImageCompressor.compress(original), same(original));

    final large = img.Image(width: 1600, height: 1200);
    final random = Random(42);
    for (final pixel in large) {
      pixel.setRgb(
        random.nextInt(256),
        random.nextInt(256),
        random.nextInt(256),
      );
    }
    final oversized = await File(
      '${directory.path}/large.bmp',
    ).writeAsBytes(img.encodeBmp(large));
    expect(await oversized.length(), greaterThan(1000000));

    final compressed = (await UploadImageCompressor.compress(oversized))!;
    addTearDown(() => compressed.parent.delete(recursive: true));
    expect(await compressed.length(), lessThanOrEqualTo(1000000));
    final decoded = img.decodeJpg(await compressed.readAsBytes())!;
    expect(decoded.width, greaterThanOrEqualTo(1100));
    expect(decoded.width / decoded.height, closeTo(4 / 3, 0.01));
  });
}
