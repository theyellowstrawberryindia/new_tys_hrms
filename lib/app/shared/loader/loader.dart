/*
 *  Created by Yellow Strawberry LLP on 23/05/26, 1:09 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 23/05/26, 1:09 pm
 *
 */

import 'package:hrms_ys/app/shared/packages.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: false,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              isDark ? AssetPath.darkModeLoaderIcon : AssetPath.loaderIcon,
              width: 40,
            ),
            SizedBox(
              width: 90,
              height: 90,
              child: CircularProgressIndicator(
                color: isDark ? Colors.white : AppColor.kPrimaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
