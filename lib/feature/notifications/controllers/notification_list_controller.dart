import 'dart:convert';

import 'package:get/get.dart';
import 'package:mcqanalysis/core/local_storage/user_status.dart';
import 'package:mcqanalysis/core/network/api_client.dart';

import '../../settings/controllers/user_info_controller.dart';
import '../models/notification_model.dart';

class NotificationListController extends GetxController {
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      final accessToken = UserStatus.getAccessToken();
      if (accessToken == null || accessToken.trim().isEmpty) {
        _setError('Please log in to view notifications.');
        return;
      }

      await _ensureUserInfoLoaded();

      final response = await ApiClient.get(
        'notifications?audience=user&page=1&limit=50',
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['success'] == true) {
          final data = body['data'];
          final List<dynamic> list;
          if (data is List) {
            list = data;
          } else if (data is Map<String, dynamic> && data['data'] is List) {
            list = data['data'] as List<dynamic>;
          } else {
            list = const [];
          }
          notifications.assignAll(
            list
                .map(
                  (e) =>
                      NotificationModel.fromJson(e as Map<String, dynamic>),
                )
                .toList(),
          );
        } else {
          _setError(body['message'] as String? ?? 'Failed to load notifications');
        }
      } else {
        _setError('Server error: ${response.statusCode}');
      }
    } catch (e) {
      _setError('Could not connect. Please check your internet.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _ensureUserInfoLoaded() async {
    if (!Get.isRegistered<UserInfoController>()) {
      await Get.put(UserInfoController()).fetchUserInfo();
      return;
    }
    final userInfoController = Get.find<UserInfoController>();
    if (userInfoController.userInfoList.isEmpty) {
      await userInfoController.fetchUserInfo();
    }
  }

  void _setError(String message) {
    hasError.value = true;
    errorMessage.value = message;
  }
}
