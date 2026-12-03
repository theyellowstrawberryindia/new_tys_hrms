import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

typedef AvailableAppUpdate = ({String key, String versionLabel});

class AppUpdateService {
  static const _appStoreId = String.fromEnvironment('APP_STORE_ID');
  Uri? _appStoreListing;

  Future<AvailableAppUpdate?> availableUpdate() async {
    if (kIsWeb) return null;
    try {
      final info = await PackageInfo.fromPlatform();
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final update = await InAppUpdate.checkForUpdate().timeout(
            const Duration(seconds: 8),
          );
          final build = update.availableVersionCode;
          return update.updateAvailability ==
                      UpdateAvailability.updateAvailable &&
                  build != null &&
                  build > 0
              ? (key: 'android:$build', versionLabel: 'Build $build')
              : null;
        case TargetPlatform.iOS:
          final client = Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 5),
            ),
          );
          try {
            final response = await client.get<String>(
              'https://itunes.apple.com/lookup',
              queryParameters: {
                if (_appStoreId.isEmpty)
                  'bundleId': info.packageName
                else
                  'id': _appStoreId,
                'country': const String.fromEnvironment(
                  'APP_STORE_COUNTRY',
                  defaultValue: 'in',
                ),
              },
              options: Options(responseType: ResponseType.plain),
            );
            final data = jsonDecode(response.data ?? '');
            final results = data is Map ? data['results'] : null;
            if (results is! List || results.isEmpty) return null;
            final listing = results.first;
            if (listing is! Map ||
                (_appStoreId.isEmpty &&
                    listing['bundleId'] != info.packageName)) {
              return null;
            }
            final link = listing['trackViewUrl'];
            if (link is String) {
              final uri = Uri.tryParse(link);
              if (uri?.scheme == 'https' && uri?.host == 'apps.apple.com') {
                _appStoreListing = uri;
              }
            }
            final version = listing['version'];
            return version is String && _isNewer(version, info.version)
                ? (key: 'ios:$version', versionLabel: 'Version $version')
                : null;
          } finally {
            client.close(force: true);
          }
        default:
          return null;
      }
    } catch (_) {
      // Store checks are optional and must not block app startup.
      return null;
    }
  }

  Future<bool> openStore() async {
    if (kIsWeb) return false;
    try {
      final info = await PackageInfo.fromPlatform();
      final link = switch (defaultTargetPlatform) {
        TargetPlatform.android => Uri.https(
          'play.google.com',
          '/store/apps/details',
          {'id': info.packageName},
        ),
        TargetPlatform.iOS =>
          _appStoreListing ??
              (int.tryParse(_appStoreId) != null
                  ? Uri.https('apps.apple.com', '/app/id$_appStoreId')
                  : Uri(
                      scheme: 'itms-apps',
                      host: 'search.itunes.apple.com',
                      path: '/WebObjects/MZSearch.woa/wa/search',
                      queryParameters: {'term': info.appName},
                    )),
        _ => null,
      };
      return link != null &&
          await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  bool _isNewer(String candidate, String installed) {
    final latest = candidate.split('.').map(int.tryParse).toList();
    final current = installed.split('.').map(int.tryParse).toList();
    if (latest.contains(null) || current.contains(null)) return false;

    for (var i = 0; i < latest.length || i < current.length; i++) {
      final left = i < latest.length ? latest[i]! : 0;
      final right = i < current.length ? current[i]! : 0;
      if (left != right) return left > right;
    }
    return false;
  }
}
