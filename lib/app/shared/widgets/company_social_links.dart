import '../packages.dart';
import 'common_social_icon.dart';

class CompanySocialLinks extends StatelessWidget {
  const CompanySocialLinks({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,

      children: [
        CommonSocialIcon.glyph(
          iconData: IconData(0xf16d, fontFamily: "SocialBrands"),
          tooltip: "Instagram",
          url: "https://www.instagram.com/tysindia/",
        ),

        CommonSocialIcon.glyph(
          iconData: IconData(0xf08c, fontFamily: "SocialBrands"),
          tooltip: "LinkedIn",
          url: "https://www.linkedin.com/company/theyellowstrawberry/",
        ),

        CommonSocialIcon.glyph(
          iconData: IconData(0xf09a, fontFamily: "SocialBrands"),
          tooltip: "Facebook",
          url: "https://facebook.com",
        ),

        CommonSocialIcon.glyph(
          iconData: IconData(0xf099, fontFamily: "SocialBrands"),
          tooltip: "Twitter",
          url: "https://x.com/tysindia",
        ),
      ],
    );
  }
}
