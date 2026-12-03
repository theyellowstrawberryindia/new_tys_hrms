import 'dart:io';
import 'dart:typed_data';

import '../../../core/configs/app_configs.dart';

/// A temporary copy of the profile image used for biometric attendance.
class AttendanceProfilePhoto {
  AttendanceProfilePhoto._(this.file, this._directory);

  final File file;
  final Directory _directory;

  static const _maxBytes = 8 * 1024 * 1024;
  static const _timeout = Duration(seconds: 8);

  static Future<AttendanceProfilePhoto?> download(String? source) async {
    final name = source?.trim();
    if (name == null ||
        name.isEmpty ||
        name == '.' ||
        name == '..' ||
        name.contains(RegExp(r'[/\\]'))) {
      return null;
    }

    final uri = Uri.parse(
      AppConfig.imageBaseURL,
    ).resolve('storage/uploads/${Uri.encodeComponent(name)}');
    final client = HttpClient()..connectionTimeout = _timeout;
    Directory? directory;
    try {
      final bytes = await _download(client, uri).timeout(_timeout);
      if (bytes == null) return null;

      final extension = _imageExtension(bytes);
      if (extension == null) return null;

      directory = await Directory.systemTemp.createTemp('hrms-attendance-');
      final file = File('${directory.path}/profile.$extension');
      await file.writeAsBytes(bytes);
      return AttendanceProfilePhoto._(file, directory);
    } on Exception {
      await _delete(directory);
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static Future<Uint8List?> _download(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    request.followRedirects = false;
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok ||
        response.contentLength > _maxBytes) {
      return null;
    }

    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response) {
      if (bytes.length + chunk.length > _maxBytes) return null;
      bytes.add(chunk);
    }
    return bytes.takeBytes();
  }

  static String? _imageExtension(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return 'jpg';
    }
    const png = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
    if (bytes.length >= png.length &&
        png.indexed.every((entry) => bytes[entry.$1] == entry.$2)) {
      return 'png';
    }
    return null;
  }

  Future<void> dispose() => _delete(_directory);

  static Future<void> _delete(Directory? directory) async {
    try {
      await directory?.delete(recursive: true);
    } on FileSystemException {
      // A cleanup failure must not change the attendance result.
    }
  }
}
