import 'dart:io';
import 'dart:ui' as ui;

class BankDocumentImageValidator {
  static Future<String?> validate(File file) async {
    try {
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        return 'This image is empty. Choose another photo.';
      }

      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 128,
        allowUpscaling: false,
      );
      try {
        final frame = await codec.getNextFrame();
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
      return null;
    } on Exception {
      return 'This image could not be read. Choose another photo.';
    }
  }
}
