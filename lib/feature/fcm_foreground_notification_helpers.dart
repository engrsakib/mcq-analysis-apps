import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../core/utils/html_content.dart';
import 'notifications/controllers/custom_notification_popup_controller.dart';

const String defaultForegroundNotificationTitle = 'MCQ Analysis';

String resolveForegroundNotificationTitle(RemoteMessage message) {
  final notification = message.notification;
  final fromNotification = notification?.title?.trim();
  if (fromNotification != null && fromNotification.isNotEmpty) {
    return stripHtmlToPlainText(fromNotification);
  }

  for (final key in ['subject', 'title']) {
    final value = message.data[key]?.toString().trim();
    if (value != null && value.isNotEmpty) {
      return stripHtmlToPlainText(value);
    }
  }

  return defaultForegroundNotificationTitle;
}

String resolveForegroundNotificationBody(RemoteMessage message) {
  final notification = message.notification;
  final fromNotification = notification?.body?.trim();
  if (fromNotification != null && fromNotification.isNotEmpty) {
    return stripHtmlToPlainText(fromNotification);
  }

  for (final key in ['body', 'description']) {
    final value = message.data[key]?.toString().trim();
    if (value != null && value.isNotEmpty) {
      return stripHtmlToPlainText(value);
    }
  }

  return '';
}

int foregroundNotificationIdFromMessage(RemoteMessage message) {
  final notificationId = message.data['notificationId']?.toString().trim();
  if (notificationId != null && notificationId.isNotEmpty) {
    return notificationId.hashCode;
  }
  return message.hashCode;
}

String? buildLocalNotificationTapPayload(RemoteMessage message) {
  if (!CustomNotificationPopupController.isCustomCampaignMessage(message)) {
    return null;
  }

  final notificationId = message.data['notificationId']?.toString().trim() ?? '';
  return jsonEncode({
    'kind': CustomNotificationPopupController.customCampaignKind,
    'notificationId': notificationId,
  });
}

RemoteMessage? remoteMessageFromLocalNotificationPayload(String? payload) {
  if (payload == null || payload.trim().isEmpty) return null;

  try {
    final decoded = jsonDecode(payload);
    if (decoded is! Map) return null;
    final map = Map<String, dynamic>.from(decoded);
    final kind = map['kind']?.toString();
    if (kind != CustomNotificationPopupController.customCampaignKind) {
      return null;
    }

    return RemoteMessage(
      data: {
        'kind': kind,
        'notificationId': map['notificationId']?.toString() ?? '',
      },
    );
  } catch (_) {
    return null;
  }
}
