import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import 'exam_activity_sync_service.dart';
import '../offline/offline_submission_queue.dart';

class ConnectivitySyncService extends GetxService {
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _syncInProgress = false;

  Future<ConnectivitySyncService> init() async {
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      _onConnectivityChanged(results);
    });
    unawaited(syncAll(showFeedback: false));
    return this;
  }

  Future<void> _onConnectivityChanged(List<ConnectivityResult> results) async {
    final online = results.any((r) => r != ConnectivityResult.none);
    if (online) {
      await syncAll(showFeedback: true);
    }
  }

  Future<void> syncAll({bool showFeedback = false}) async {
    await ExamActivitySyncService.syncPendingActivityEvents();
    await syncPendingSubmissions(showFeedback: showFeedback);
  }

  Future<void> syncPendingSubmissions({bool showFeedback = false}) async {
    if (_syncInProgress) return;
    _syncInProgress = true;

    try {
      final pending = OfflineSubmissionQueue.listFifo();
      for (final item in pending) {
        try {
          final response = await ApiClient.post(
            'results/',
            body: item.payload,
          );
          if (response.statusCode == 200 || response.statusCode == 201) {
            await OfflineSubmissionQueue.remove(item.id);
            if (showFeedback) {
              Get.snackbar(
                'Synced',
                'Your offline exam submission was uploaded.',
                snackPosition: SnackPosition.BOTTOM,
              );
            }
          } else {
            await OfflineSubmissionQueue.update(item.withRetryIncrement());
          }
        } on DioException {
          await OfflineSubmissionQueue.update(item.withRetryIncrement());
          break;
        } catch (_) {
          await OfflineSubmissionQueue.update(item.withRetryIncrement());
          break;
        }
      }
    } finally {
      _syncInProgress = false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
