import 'package:hive/hive.dart';

import '../../../core/local_storage/hive_boxes.dart';

class ExamCacheStore {
  ExamCacheStore._();

  static Box<dynamic> get _box => Hive.box(HiveBoxes.examCache);

  static String _key(int examNumber) => 'exam_$examNumber';

  static Future<void> saveExamJson(int examNumber, Map<String, dynamic> json) {
    return _box.put(_key(examNumber), json);
  }

  static Map<String, dynamic>? getExamJson(int examNumber) {
    final raw = _box.get(_key(examNumber));
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }

  static bool hasCache(int examNumber) => _box.containsKey(_key(examNumber));
}
