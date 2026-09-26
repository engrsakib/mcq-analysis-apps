import 'dart:convert';

import 'package:get/get.dart';
import 'package:mcqanalysis/core/local_storage/user_status.dart';
import 'package:mcqanalysis/core/network/api_client.dart';

import '../models/notification_model.dart';

class NotificationListController extends GetxController {
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> fetchNotifications() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      final accessToken = UserStatus.getAccessToken();
      if (accessToken == null || accessToken.trim().isEmpty) {
        _setError('Please log in to view notifications.');
        notifications.clear();
        return;
      }

      final response = await ApiClient.get(
        'notifications?audience=user&page=1&limit=50',
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 401) {
        _setError('Session expired. Please log in again.');
        notifications.clear();
        return;
      }

      if (response.statusCode != 200) {
        _setError('Server error: ${response.statusCode}');
        notifications.clear();
        return;
      }

      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) {
        _setError('Unexpected response from server.');
        notifications.clear();
        return;
      }

      if (body['success'] != true) {
        _setError(body['message']?.toString() ?? 'Failed to load notifications');
        notifications.clear();
        return;
      }

      final list = _extractNotificationList(body['data']);
      final parsed = <NotificationModel>[];

      for (final item in list) {
        if (item is! Map) continue;
        try {
          final model = NotificationModel.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (model.id.isEmpty) continue;
          parsed.add(model);
        } catch (e) {
          // Skip malformed rows; keep the rest visible.
          continue;
        }
      }

      notifications.assignAll(parsed);
    } on FormatException {
      _setError('Could not read notification data.');
      notifications.clear();
    } catch (e) {
      _setError('Could not load notifications. Check your connection.');
      notifications.clear();
    } finally {
      isLoading.value = false;
    }
  }

  List<dynamic> _extractNotificationList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final nested = data['data'];
      if (nested is List) return nested;
    }
    return const [];
  }

  void _setError(String message) {
    hasError.value = true;
    errorMessage.value = message;
  }

  Future<void> markAsRead(String notificationId) async {
    if (notificationId.isEmpty) return;

    try {
      final response = await ApiClient.patch(
        'notifications/$notificationId/read',
      );
      if (response.statusCode != 200) return;

      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index < 0) return;

      final current = notifications[index];
      notifications[index] = NotificationModel(
        id: current.id,
        title: current.title,
        description: current.description,
        module: current.module,
        userId: current.userId,
        time: current.time,
        isRead: true,
        createdAt: current.createdAt,
        kind: current.kind,
        campaignId: current.campaignId,
      );
      notifications.refresh();
    } catch (_) {}
  }
}
