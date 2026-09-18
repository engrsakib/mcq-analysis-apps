import 'package:hive/hive.dart';

import '../../../core/local_storage/hive_boxes.dart';
import 'pending_activity_event.dart';

class OfflineActivityQueue {
  OfflineActivityQueue._();

  static Box<dynamic> get _box => Hive.box(HiveBoxes.pendingActivities);

  static Future<void> enqueue(PendingActivityEvent item) {
    return _box.put(item.id, item.toJson());
  }

  static List<PendingActivityEvent> listFifo() {
    final items = <PendingActivityEvent>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw is Map) {
        items.add(
          PendingActivityEvent.fromJson(Map<String, dynamic>.from(raw)),
        );
      }
    }
    return items;
  }

  static Future<void> remove(String id) {
    return _box.delete(id);
  }

  static Future<void> update(PendingActivityEvent item) {
    return _box.put(item.id, item.toJson());
  }
}
