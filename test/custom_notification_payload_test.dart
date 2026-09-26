import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/notifications/controllers/custom_notification_popup_controller.dart';
import 'package:mcqanalysis/feature/notifications/models/notification_model.dart';

void main() {
  test('detects custom campaign FCM data', () {
    const message = RemoteMessage(
      data: {'kind': 'custom_campaign', 'notificationId': 'abc123'},
    );
    expect(
      CustomNotificationPopupController.isCustomCampaignMessage(message),
      isTrue,
    );
  });

  test('parses custom campaign payload from data map', () {
    const message = RemoteMessage(
      data: {
        'kind': 'custom_campaign',
        'notificationId': 'n1',
        'subject': 'Hello',
        'body': 'World message',
      },
    );

    final controller = CustomNotificationPopupController();
    final model = controller.notificationFromMessage(message);

    expect(model, isNotNull);
    expect(model!.id, 'n1');
    expect(model.title, 'Hello');
    expect(model.description, 'World message');
    expect(model.isCustomCampaign, isTrue);
  });

  test('NotificationModel.fromJson reads kind and campaignId', () {
    final model = NotificationModel.fromJson({
      '_id': 'x1',
      'title': 'T',
      'description': 'D',
      'module': 'admin-broadcast',
      'userId': 'u1',
      'time': '2026-01-01T00:00:00.000Z',
      'createdAt': '2026-01-01T00:00:00.000Z',
      'isRead': false,
      'kind': 'custom_campaign',
      'campaignId': 'c1',
    });

    expect(model.kind, 'custom_campaign');
    expect(model.campaignId, 'c1');
    expect(model.isCustomCampaign, isTrue);
  });
}
