import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/fcm_foreground_notification_helpers.dart';
import 'package:mcqanalysis/feature/notifications/controllers/custom_notification_popup_controller.dart';

void main() {
  test('resolveForegroundNotificationTitle prefers subject for campaigns', () {
    const message = RemoteMessage(
      data: {
        'kind': 'custom_campaign',
        'subject': 'Campaign subject',
        'title': 'Other title',
      },
    );
    expect(resolveForegroundNotificationTitle(message), 'Campaign subject');
  });

  test('resolveForegroundNotificationBody reads body from data', () {
    const message = RemoteMessage(
      data: {'body': 'Hello world', 'description': 'ignored'},
    );
    expect(resolveForegroundNotificationBody(message), 'Hello world');
  });

  test('foregroundNotificationIdFromMessage uses notificationId hash', () {
    const a = RemoteMessage(
      data: {'notificationId': 'abc123'},
    );
    const b = RemoteMessage(
      data: {'notificationId': 'abc123'},
    );
    const c = RemoteMessage(
      data: {'notificationId': 'other'},
    );

    expect(
      foregroundNotificationIdFromMessage(a),
      foregroundNotificationIdFromMessage(b),
    );
    expect(
      foregroundNotificationIdFromMessage(a),
      isNot(foregroundNotificationIdFromMessage(c)),
    );
  });

  test('buildLocalNotificationTapPayload encodes custom campaign', () {
    const message = RemoteMessage(
      data: {
        'kind': CustomNotificationPopupController.customCampaignKind,
        'notificationId': 'n99',
      },
    );

    final payload = buildLocalNotificationTapPayload(message);
    expect(payload, isNotNull);
    expect(payload, contains('custom_campaign'));
    expect(payload, contains('n99'));

    final restored = remoteMessageFromLocalNotificationPayload(payload);
    expect(restored, isNotNull);
    expect(
      CustomNotificationPopupController.isCustomCampaignMessage(restored!),
      isTrue,
    );
    expect(restored.data['notificationId'], 'n99');
  });
}
