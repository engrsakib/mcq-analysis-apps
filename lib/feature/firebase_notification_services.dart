import 'dart:developer' as development;
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import 'fcm_foreground_notification_helpers.dart';
import 'fcm_token_service.dart';
import 'notifications/controllers/custom_notification_popup_controller.dart';
import 'notifications/screens/notification_screen.dart';

class FirebaseNotificationServices {
  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
    'mcq_analysis_high_importance',
    'MCQ Analysis',
    description: 'App notifications',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  static bool _localNotificationsInitialized = false;

  static void _ensurePopupController() {
    if (!Get.isRegistered<CustomNotificationPopupController>()) {
      Get.put(CustomNotificationPopupController(), permanent: true);
    }
  }

  static void _onLocalNotificationTap(NotificationResponse response) {
    final campaignMessage =
        remoteMessageFromLocalNotificationPayload(response.payload);
    if (campaignMessage != null) {
      _ensurePopupController();
      Get.find<CustomNotificationPopupController>()
          .openFromNotificationTap(campaignMessage);
      return;
    }

    if (Get.context != null) {
      Get.to(() => NotificationScreen());
    }
  }

  static Future<void> _initLocalNotifications() async {
    if (_localNotificationsInitialized) return;

    const androidInit =
        AndroidInitializationSettings('@drawable/ic_notification');
    const iosInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    if (!kIsWeb && Platform.isAndroid) {
      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(_androidChannel);
      await androidPlugin?.requestNotificationsPermission();
    }

    _localNotificationsInitialized = true;
  }

  Future<void> showForegroundNotification(RemoteMessage message) async {
    await _initLocalNotifications();

    final title = resolveForegroundNotificationTitle(message);
    final body = resolveForegroundNotificationBody(message);
    final notificationId = foregroundNotificationIdFromMessage(message);
    final payload = buildLocalNotificationTapPayload(message);

    const androidDetails = AndroidNotificationDetails(
      'mcq_analysis_high_importance',
      'MCQ Analysis',
      channelDescription: 'App notifications',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBadge: true,
    );
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _localNotifications.show(
      notificationId,
      title,
      body,
      details,
      payload: payload,
    );
  }

  Future<void> initFCM() async {
    await _initLocalNotifications();

    final settings = await firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      development.log('FCM: user granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      development.log('FCM: provisional permission');
    } else {
      development.log('FCM: permission denied');
    }

    FcmTokenService.listenForTokenRefresh();

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      development.log('Notification opened app: ${message.messageId}');
      _handleNotificationOpen(message);
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      if (CustomNotificationPopupController.isCustomCampaignMessage(message)) {
        _ensurePopupController();
        await Get.find<CustomNotificationPopupController>()
            .handleRemoteMessage(message);
        await showForegroundNotification(message);
        return;
      }
      await showForegroundNotification(message);
    });

    final initialMessage = await firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      Future.microtask(() => _handleNotificationOpen(initialMessage));
    }
  }

  void _handleNotificationOpen(RemoteMessage message) {
    if (CustomNotificationPopupController.isCustomCampaignMessage(message)) {
      _ensurePopupController();
      Get.find<CustomNotificationPopupController>()
          .openFromNotificationTap(message);
      return;
    }
    Get.to(() => NotificationScreen());
  }
}
