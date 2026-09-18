import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../offline/offline_activity_queue.dart';
import '../offline/pending_activity_event.dart';

class ExamActivitySyncService {
  ExamActivitySyncService._();

  static Future<void> recordExamStartedOrQueue({
    required int examNumber,
    required String sessionStartedAt,
  }) async {
    final body = {
      'exam_number': examNumber,
      'sessionStartedAt': sessionStartedAt,
    };
    final id = 'exam_started_${examNumber}_$sessionStartedAt';

    try {
      await ApiClient.post('activity/me/exam-started', body: body);
    } on DioException {
      await OfflineActivityQueue.enqueue(
        PendingActivityEvent(
          id: id,
          endpoint: 'activity/me/exam-started',
          body: body,
        ),
      );
    } catch (_) {
      await OfflineActivityQueue.enqueue(
        PendingActivityEvent(
          id: id,
          endpoint: 'activity/me/exam-started',
          body: body,
        ),
      );
    }
  }

  static Future<void> syncPendingActivityEvents() async {
    final pending = OfflineActivityQueue.listFifo();
    for (final item in pending) {
      try {
        final response = await ApiClient.post(item.endpoint, body: item.body);
        if (response.statusCode == 200 ||
            response.statusCode == 201 ||
            response.statusCode == 409) {
          await OfflineActivityQueue.remove(item.id);
        } else {
          await OfflineActivityQueue.update(item.withRetryIncrement());
        }
      } on DioException {
        await OfflineActivityQueue.update(item.withRetryIncrement());
        break;
      } catch (_) {
        await OfflineActivityQueue.update(item.withRetryIncrement());
        break;
      }
    }
  }
}
