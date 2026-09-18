import 'package:hive/hive.dart';

import '../../../core/local_storage/hive_boxes.dart';
import 'pending_exam_submission.dart';

class OfflineSubmissionQueue {
  OfflineSubmissionQueue._();

  static Box<dynamic> get _box => Hive.box(HiveBoxes.pendingSubmissions);

  static Future<void> enqueue(PendingExamSubmission item) {
    return _box.put(item.id, item.toJson());
  }

  static List<PendingExamSubmission> listFifo() {
    final items = <PendingExamSubmission>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw is Map) {
        items.add(
          PendingExamSubmission.fromJson(Map<String, dynamic>.from(raw)),
        );
      }
    }
    items.sort(
      (a, b) => a.clientSubmittedAt.compareTo(b.clientSubmittedAt),
    );
    return items;
  }

  static Future<void> remove(String id) {
    return _box.delete(id);
  }

  static Future<void> update(PendingExamSubmission item) {
    return _box.put(item.id, item.toJson());
  }
}
