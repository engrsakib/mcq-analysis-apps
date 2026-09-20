import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

class ExamProctoringService {
  ExamProctoringService._();

  static Future<void> sendEvent({
    required int examNumber,
    required String eventType,
    required String occurredAt,
    String? endedAt,
  }) async {
    try {
      await ApiClient.post(
        'results/proctoring-event',
        body: {
          'exam_number': examNumber,
          'eventType': eventType,
          'occurredAt': occurredAt,
          if (endedAt != null) 'endedAt': endedAt,
        },
      );
    } on DioException catch (e) {
      print('[ExamProctoringService] network error: ${e.message}');
    } catch (e) {
      print('[ExamProctoringService] error: $e');
    }
  }

  static String isoNow() => DateTime.now().toUtc().toIso8601String();
}
