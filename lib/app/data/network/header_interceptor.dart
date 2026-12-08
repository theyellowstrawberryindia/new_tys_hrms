/*
 *  Created by Deepak Gupta on 07/10/25, 12:33 pm
 *  Copyright (c) 2025 . All rights reserved.
 */

// Dart imports:
import 'dart:developer' show log;
import 'dart:io';

// Package imports:
import 'package:dio/dio.dart';
import 'package:hrms_ys/app/modules/auth/bindings/auth_binding.dart';
import 'package:get/get.dart' hide FormData;
import 'package:hrms_ys/app/modules/auth/views/auth_screen.dart';

import '../../core/utils/app_storage.dart';



class HeaderInterceptor extends Interceptor {

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final head = _headers;
    if (options.data is FormData) head.remove(HttpHeaders.contentTypeHeader);
    options.headers.addAll(head);
    log("REQUEST URL: ${options.uri}");
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final path = err.requestOptions.uri.path;
    final token = AppStorage.getUserToken();
    final requestToken = err.requestOptions.headers[HttpHeaders.authorizationHeader];
    if (!path.endsWith('/login') &&
        err.response?.statusCode == 401 &&
        AppStorage.isLoggedIn() &&
        token.isNotEmpty &&
        requestToken == 'Bearer $token') {
      AppStorage.instance.clearAll();
      Future<void>.delayed(Duration.zero, () {
        if (!AppStorage.isLoggedIn()) {
          Get.offAll(() => const AuthScreen(), binding: AuthBinding());
        }
      });
    }

    return handler.next(err);
  }

  Map<String, String> get _headers {
    Map<String, String> map = {
      HttpHeaders.acceptHeader: 'application/json',
      HttpHeaders.contentTypeHeader: 'application/json',
    };

    final token = AppStorage.instance.valueFor(StorageKey.accessToken);

    if (token != null && token.toString().isNotEmpty) {
      map[HttpHeaders.authorizationHeader] = 'Bearer $token';
    }
    return map;
  }
}
