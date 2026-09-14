import 'dart:developer' as development;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:mcqanalysis/feature/home/controllers/notification_controller.dart';

class FirebaseNotificationServices {
  final NotificationController notificationController = NotificationController();

  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;

  @pragma('vm:entry-point')
  Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    print('Handling a background message: ${message.messageId}');
  }


  initFCM() async{
    NotificationSettings settings = await firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }

    await firebaseMessaging.deleteToken();
    String? token = await firebaseMessaging.getToken();
    development.log("FCM Token: $token");
    notificationController.sendTokenOnServer(token ?? '');

    FirebaseMessaging.onMessageOpenedApp.listen(
            (RemoteMessage message) {
          print('A new onMessageOpenedApp event was published!');
          // if (message.notification != null) {
          //   String title = message.notification!.title ?? '';
          //   SnackbarHelper.showMsg(context: Get.context!, message: '$title');
          //
          // }
        }
    );

    FirebaseMessaging.onMessage.listen(
            (RemoteMessage message) {
          bool isChatting = Get.currentRoute.contains('ChatScreen');
          if (!isChatting) {
            // NotificationService notificationService = NotificationService();
            // notificationService.showNotification(
            //   id: 0,
            //   title: message.notification?.title ?? '',
            //   body: message.notification?.body ?? '',
            // );
          } else {
            print("User is already in ChatScreen. Skipping local notification.");
          }
        }
    );

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
}