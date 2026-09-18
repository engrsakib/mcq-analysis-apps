import 'dart:developer' as development;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';

import '../core/const/string_const/api_endpoint.dart';
import '../core/local_storage/user_status.dart';
import '../core/network/api_client.dart';
import 'settings/controllers/user_info_controller.dart';

class FcmTokenService {
  static Future<void> registerForLoggedInUser() async {
    final accessToken = UserStatus.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) return;

    UserInfoController userInfoController;
    if (Get.isRegistered<UserInfoController>()) {
      userInfoController = Get.find<UserInfoController>();
    } else {
      userInfoController = Get.put(UserInfoController());
    }

    if (userInfoController.userInfoList.isEmpty) {
      await userInfoController.fetchUserInfo();
    }
    if (userInfoController.userInfoList.isEmpty) return;

    await registerTokenForUser(userInfoController.userInfoList.first.id);
  }

  static Future<void> registerTokenForUser(String userId) async {
    if (userId.trim().isEmpty) return;

    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null || fcmToken.isEmpty) return;

      development.log('Registering FCM token for user $userId');

      final response = await ApiClient.post(
        APIEndpoin.saveFcmToken,
        body: {
          'userId': userId,
          'token': fcmToken,
        },
      );

      development.log(
        'save-token response: ${response.statusCode} ${response.body}',
      );

      if (response.statusCode != 200) {
        development.log('Failed to save FCM token: ${response.body}');
      }
    } catch (e, st) {
      development.log('Error saving FCM token', error: e, stackTrace: st);
    }
  }

  static void listenForTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh.listen((_) {
      registerForLoggedInUser();
    });
  }
}
