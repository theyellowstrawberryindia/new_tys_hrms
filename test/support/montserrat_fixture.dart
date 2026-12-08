import 'dart:ui' show FontWeight;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> mockMontserrat(TestDefaultBinaryMessenger messenger) async {
  const codec = StandardMessageCodec();
  // Supply a bundled font to keep widget rendering independent of HTTP.
  final font = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
  final manifest =
      codec.decodeMessage(await rootBundle.load('AssetManifest.bin'))
          as Map<Object?, Object?>;
  const fontAssets = [
    'Montserrat-Regular.ttf',
    'Montserrat-Medium.ttf',
    'Montserrat-SemiBold.ttf',
    'Montserrat-Bold.ttf',
  ];
  for (final asset in fontAssets) {
    manifest[asset] = [
      {'asset': asset},
    ];
  }
  messenger.setMockMessageHandler('flutter/assets', (message) async {
    final asset = const StringCodec().decodeMessage(message);
    if (asset == 'AssetManifest.bin') return codec.encodeMessage(manifest);
    if (fontAssets.contains(asset)) return font;
    return messenger.delegate.send('flutter/assets', message);
  });

  // Finish font registration before mounting widgets that listen for changes.
  await GoogleFonts.pendingFonts([
    GoogleFonts.montserrat(),
    GoogleFonts.montserrat(fontWeight: FontWeight.w500),
    GoogleFonts.montserrat(fontWeight: FontWeight.w600),
    GoogleFonts.montserrat(fontWeight: FontWeight.w700),
  ]);
}

void clearMockMontserrat(TestDefaultBinaryMessenger messenger) {
  messenger.setMockMessageHandler('flutter/assets', null);
}
