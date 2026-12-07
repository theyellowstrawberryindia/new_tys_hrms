import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';

import '../loader/loader.dart';

class ImageUploadFlow {
  static Future<File?> crop(
    String path, {
    required String title,
    bool profilePhoto = false,
  }) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: path,
      aspectRatio: profilePhoto
          ? const CropAspectRatio(ratioX: 1, ratioY: 1)
          : null,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 95,
      uiSettings: [
        AndroidUiSettings(toolbarTitle: title, lockAspectRatio: profilePhoto),
        IOSUiSettings(
          title: title,
          cropStyle: profilePhoto ? CropStyle.circle : CropStyle.rectangle,
          aspectRatioLockEnabled: profilePhoto,
          resetAspectRatioEnabled: !profilePhoto,
        ),
      ],
    );
    return cropped == null ? null : File(cropped.path);
  }

  static Future<T> withLoader<T>(Future<T> Function() operation) async {
    final context = Get.overlayContext;
    if (context == null) return operation();

    FocusManager.instance.primaryFocus?.unfocus();
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AppLoadingIndicator(),
    );
    navigator.push(route);
    try {
      return await operation();
    } finally {
      if (navigator.mounted && route.isActive) navigator.removeRoute(route);
    }
  }
}
