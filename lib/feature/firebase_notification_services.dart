import 'dart:developer' as development;
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import 'fcm_token_service.dart';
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
  );

  static bool _localNotificationsInitialized = false;

  static Future<void> _initLocalNotifications() async {
    if (_localNotificationsInitialized) return;

    const androidInit = AndroidInitializationSettings('@drawable/ic_notification');
    const iosInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (_) {
        if (Get.context != null) {
          Get.to(() => NotificationScreen());
        }
      },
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

    final notification = message.notification;
    final title = notification?.title ??
        message.data['title']?.toString() ??
        'MCQ Analysis';
    final body = notification?.body ??
        message.data['body']?.toString() ??
        message.data['description']?.toString() ??
        '';

    const androidDetails = AndroidNotificationDetails(
      'mcq_analysis_high_importance',
      'MCQ Analysis',
      channelDescription: 'App notifications',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _localNotifications.show(
      message.hashCode,
      title,
      body,
      details,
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
      Get.to(() => NotificationScreen());
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      await showForegroundNotification(message);
    });

    final initialMessage = await firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      Future.microtask(() => Get.to(() => NotificationScreen()));
    }
  }
}
