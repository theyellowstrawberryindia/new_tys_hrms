import 'package:url_launcher/url_launcher.dart';

import '../../../shared/packages.dart';
import '../../../shared/widgets/common_svg_icon.dart';
import '../../../shared/widgets/glass_surface.dart';
import 'holiday_artwork.dart';

class HolidayThumbnail extends StatelessWidget {
  const HolidayThumbnail({super.key, required this.holidayName});

  final String? holidayName;

  @override
  Widget build(BuildContext context) {
    final artwork = HolidayArtwork.forName(holidayName);
    const fallback = Center(
      child: GlassIconTile(
        size: 36,
        tint: AppColor.kPrimaryColor,
        child: CommonSvgIcon(
          asset: AssetPath.holidayIcon,
          size: 20,
          color: AppColor.kPrimaryColor,
        ),
      ),
    );

    return SizedBox.square(
      dimension: 64,
      child: GlassSurface(
        radius: BorderRadius.circular(14),
        padding: const EdgeInsets.all(3),
        emphasized: true,
        child: artwork == null
            ? fallback
            : Image.network(
                artwork.thumbnailUrl,
                headers: const {
                  'User-Agent': 'TYS-HRMS (https://theyellowstrawberry.com/)',
                },
                width: double.infinity,
                height: double.infinity,
                fit: artwork.keepFullImage ? BoxFit.contain : BoxFit.cover,
                excludeFromSemantics: true,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (frame == null) return fallback;

                  return Tooltip(
                    message:
                        '${artwork.credit} · ${artwork.license}. Open image credits.',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: InkWell(
                        onTap: () => launchUrl(
                          artwork.source,
                          mode: LaunchMode.externalApplication,
                        ),
                        child: DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Colors.white24, Colors.transparent],
                              stops: [0, .58],
                            ),
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
