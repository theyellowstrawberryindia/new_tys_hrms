/*
 * Created by Deepak Gupta on 16/12/25
 *  Copyright (c) 2025 . All rights reserved.
 */

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../firebase/notification_payload_handler.dart';
import '../utils/app_storage.dart';
import '../../shared/packages.dart';

class NotificationService {
  NotificationService._internal();

  static final NotificationService _service = NotificationService._internal();

  static NotificationService get service => _service;

  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  final hasDeliveredNotifications = false.obs;
  int _badgeRequest = 0;

  Future<void> refreshDeliveredBadge() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final request = ++_badgeRequest;
    if (!AppStorage.isLoggedIn()) {
      hasDeliveredNotifications.value = false;
      return;
    }
    final token = AppStorage.getUserToken();
    try {
      final notifications = await flutterLocalNotificationsPlugin
          .getActiveNotifications();
      if (request == _badgeRequest && _isCurrent(token)) {
        hasDeliveredNotifications.value = notifications.isNotEmpty;
      }
    } catch (error) {
      debugPrint('Delivered notification check failed: ${error.runtimeType}');
    }
  }

  void markDelivered(String token) {
    if (!_isCurrent(token)) return;
    ++_badgeRequest;
    hasDeliveredNotifications.value = true;
  }

  bool _isCurrent(String token) =>
      AppStorage.isLoggedIn() && AppStorage.getUserToken() == token;

  ///Android
  final androidPlatformChannelSpecifics = const AndroidNotificationDetails(
    'tys_hrms',
    'TYS HRMS Notification', //Required for Android 8.0 or after
    channelDescription:
        "HRMS Notifications",
    //Required for Android 8.0 or after
    importance: Importance.max,
    priority: Priority.high,
    channelShowBadge: true,
    visibility: NotificationVisibility.public,
    autoCancel: true,
    playSound: true,
    enableVibration: true
  );

  ///iOS Permission Setting
  final DarwinInitializationSettings _initializationSettingsIOS =
      const DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true,
        defaultPresentAlert: true,
      );

  final DarwinNotificationDetails _iOSPlatformChannelSpecifics =
      const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

  ///Android Permission Setting
  final AndroidInitializationSettings _initializationSettingsAndroid =
      const AndroidInitializationSettings('@mipmap/ic_launcher');

  Future<bool?> init() async {
    AppStorage.instance.listenForSignOut(() {
      ++_badgeRequest;
      hasDeliveredNotifications.value = false;
    });
    InitializationSettings initializationSettings = InitializationSettings(
      android: _initializationSettingsAndroid,
      iOS: _initializationSettingsIOS,
    );

    final initialized = await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: selectNotification,
    );
    if (Platform.isAndroid || Platform.isIOS) {
      final launch = await flutterLocalNotificationsPlugin
          .getNotificationAppLaunchDetails();
      final payload = launch?.notificationResponse?.payload;
      if (launch?.didNotificationLaunchApp == true && payload != null) {
        await handleActions(payload);
      }
    }
    return initialized;
  }

  Future<bool> permission() async {
    bool? result;
    if (Platform.isAndroid) {
      result = await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } else {
      result = await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
    return result ?? false;
  }

  void show({String title = '', String body = '', String? data}) async {
    final token = AppStorage.getUserToken();
    try {
      final platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: _iOSPlatformChannelSpecifics,
      );
      await flutterLocalNotificationsPlugin.show(
        id: Random().nextInt(10000),
        title: title,
        body: body,
        notificationDetails: platformChannelSpecifics,
        payload: '$data',
      );
      markDelivered(token);
    } catch (_) {}
  }

  Future selectNotification(
      NotificationResponse response,
      ) async {

    debugPrint("========== NOTIFICATION TAP ==========");
    debugPrint(response.payload);

    if (response.payload != null) {
      handleActions(response.payload!);
    }
  }

  Future<void> handleActions(String payload) async {
    try {
      final Map<String, dynamic> map = jsonDecode(payload);

      NotificationPayloadHandler.instance.handle(map);
    } catch (e) {
      debugPrint("Notification Parse Error => $e");
    }
  }
}
