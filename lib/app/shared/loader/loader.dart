/*
 *  Created by Yellow Strawberry LLP on 23/05/26, 1:09 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 23/05/26, 1:09 pm
 *
 */

import '../packages.dart';
import '../widgets/glass_surface.dart';

class Loader {
  static bool _isLoading = false;

  static void showLoader() {
    if (_isLoading == false) {
      FocusManager.instance.primaryFocus?.unfocus();
      _isLoading = true;
      Get.dialog(const AppLoadingIndicator(), barrierDismissible: false);
    }
  }

  static void hideLoader() {
    if (_isLoading) {
      _isLoading = false;
      Get.back();
    }
  }
}

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final ringFinish = SweepGradient(
      colors: [
        accent,
        Color.alphaBlend(Colors.white54, accent),
        accent,
        Color.alphaBlend(Colors.black12, accent),
        accent,
      ],
      stops: const [0, .25, .5, .75, 1],
    );

    return PopScope(
      canPop: false,
      child: Center(
        child: Semantics(
          label: 'Loading',
          liveRegion: true,
          excludeSemantics: true,
          child: GlassSurface(
            radius: BorderRadius.circular(56),
            frosted: true,
            subtleShadow: true,
            showRim: false,
            child: SizedBox.square(
              dimension: 112,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    isDark
                        ? AssetPath.darkModeLoaderIcon
                        : AssetPath.loaderIcon,
                    width: 62,
                    height: 62,
                    fit: BoxFit.contain,
                  ),
                  SizedBox.square(
                    dimension: 92,
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: ringFinish.createShader,
                      child: CircularProgressIndicator(
                        value: reduceMotion ? .65 : null,
                        color: accent,
                        backgroundColor: accent.withValues(alpha: .22),
                        strokeWidth: 3.5,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
