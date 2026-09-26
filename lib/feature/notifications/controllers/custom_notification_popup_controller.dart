import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:mcqanalysis/core/local_storage/user_status.dart';
import 'package:mcqanalysis/core/network/api_client.dart';

import '../models/notification_model.dart';
import '../screens/notification_screen.dart';
import '../widgets/custom_notification_popup.dart';
import 'notification_list_controller.dart';

class CustomNotificationPopupController extends GetxController {
  static const customCampaignKind = 'custom_campaign';

  final _queue = <NotificationModel>[];
  final _shownIds = <String>{};
  bool _presenting = false;

  static bool isCustomCampaignMessage(RemoteMessage message) {
    return message.data['kind']?.toString() == customCampaignKind;
  }

  NotificationModel? notificationFromMessage(RemoteMessage message) {
    if (!isCustomCampaignMessage(message)) return null;

    final id =
        message.data['notificationId']?.toString().trim() ?? '';
    final title = message.notification?.title ??
        message.data['subject']?.toString() ??
        message.data['title']?.toString() ??
        '';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        message.data['description']?.toString() ??
        '';

    if (title.isEmpty && body.isEmpty) return null;

    return NotificationModel(
      id: id.isNotEmpty ? id : message.messageId ?? '',
      title: title,
      description: body,
      module: 'admin-broadcast',
      userId: '',
      time: DateTime.now(),
      isRead: false,
      createdAt: DateTime.now(),
      kind: customCampaignKind,
    );
  }

  Future<void> handleRemoteMessage(RemoteMessage message) async {
    final model = notificationFromMessage(message);
    if (model == null) return;
    await enqueue(model);
    _refreshInboxIfRegistered();
  }

  Future<void> checkUnseenFromApi() async {
    final token = UserStatus.getAccessToken();
    if (token == null || token.trim().isEmpty) return;

    try {
      final response = await ApiClient.get('notifications/popup/unseen')
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return;

      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic> || body['success'] != true) return;

      final data = body['data'];
      if (data == null) return;
      if (data is! Map) return;

      final model = NotificationModel.fromJson(Map<String, dynamic>.from(data));
      if (model.id.isEmpty) return;
      await enqueue(model);
    } catch (_) {
      // Non-blocking on startup.
    }
  }

  Future<void> enqueue(NotificationModel notification) async {
    if (notification.id.isNotEmpty && _shownIds.contains(notification.id)) {
      return;
    }
    if (_queue.any((n) => n.id == notification.id && n.id.isNotEmpty)) {
      return;
    }

    _queue.add(notification);
    await _drainQueue();
  }

  Future<void> _drainQueue() async {
    if (_presenting || _queue.isEmpty) return;
    if (Get.context == null) return;
    if (Get.isDialogOpen == true) return;

    _presenting = true;
    final next = _queue.removeAt(0);

    if (next.id.isNotEmpty) {
      _shownIds.add(next.id);
    }

    await Get.dialog(
      CustomNotificationPopup(
        notification: next,
        onDismiss: () => Get.back(),
      ),
      barrierDismissible: true,
    );

    if (next.id.isNotEmpty) {
      await _markPopupSeen(next.id);
    }

    _presenting = false;

    if (_queue.isNotEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await _drainQueue();
    }
  }

  Future<void> _markPopupSeen(String notificationId) async {
    try {
      await ApiClient.patch('notifications/$notificationId/popup-seen');
    } catch (_) {}
  }

  void _refreshInboxIfRegistered() {
    if (Get.isRegistered<NotificationListController>()) {
      Get.find<NotificationListController>().fetchNotifications();
    }
  }

  Future<void> openFromNotificationTap(RemoteMessage message) async {
    if (isCustomCampaignMessage(message)) {
      await handleRemoteMessage(message);
      return;
    }
    Get.to(() => NotificationScreen());
  }
}
