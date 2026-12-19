/*
 *  Created by Yellow Strawberry LLP on 25/05/26, 1:18 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 25/05/26, 1:18 pm
 *
 */

import '../packages.dart';
import 'glass_surface.dart';

import 'package:url_launcher/url_launcher.dart';

class CommonSocialIcon extends StatelessWidget {
  final String? imagePath;
  final IconData? iconData;
  final String url;
  final double size;
  final String? tooltip;

  const CommonSocialIcon({
    super.key,
    required String this.imagePath,
    required this.url,
    this.size = 28,
  }) : iconData = null,
       tooltip = null;

  const CommonSocialIcon.glyph({
    super.key,
    required IconData this.iconData,
    required this.url,
    required String this.tooltip,
    this.size = 24,
  }) : imagePath = null;

  /// OPEN URL
  Future<void> _openUrl() async {
    final Uri uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (iconData case final glyph?) {
      return GlassSurface(
        radius: BorderRadius.circular(16),
        child: IconButton(
          tooltip: tooltip,
          onPressed: _openUrl,
          padding: const EdgeInsets.all(10),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: Icon(glyph, size: size, color: AppTheme.iconColor(context)),
        ),
      );
    }
    return InkWell(
      borderRadius: BorderRadius.circular(50),
      onTap: _openUrl,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Image.asset(
          imagePath!,
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
