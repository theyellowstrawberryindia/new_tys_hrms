import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class UploadImageCompressor {
  static const maxBytes = 1000000;

  /// Returns the original file if it already fits, or a compressed JPEG.
  static Future<File?> compress(File file) async {
    if (await file.length() <= maxBytes) return file;

    final jpeg = await compute(_compressJpeg, await file.readAsBytes());
    if (jpeg == null) return null;

    final directory = await Directory.systemTemp.createTemp('upload-image-');
    return File('${directory.path}/document.jpg').writeAsBytes(jpeg);
  }
}

Uint8List? _compressJpeg(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;

  final original = img.bakeOrientation(decoded);
  final landscape = original.width >= original.height;
  final longEdge = landscape ? original.width : original.height;
  for (final limit in [2600, 2200, 1800, 1450, 1100]) {
    if (limit != 2600 && longEdge <= limit) continue;

    final resized = longEdge <= limit
        ? original
        : img.copyResize(
            original,
            width: landscape ? limit : null,
            height: landscape ? null : limit,
            interpolation: img.Interpolation.average,
          );
    for (final quality in [92, 85, 78]) {
      final jpeg = img.encodeJpg(
        resized,
        quality: quality,
        chroma: img.JpegChroma.yuv420,
      );
      if (jpeg.length <= UploadImageCompressor.maxBytes) return jpeg;
    }
  }
  return null;
}
