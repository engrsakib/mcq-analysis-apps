import 'package:hive/hive.dart';

import '../../../core/local_storage/hive_boxes.dart';
import 'exam_session.dart';

class ExamSessionStore {
  ExamSessionStore._();

  static Box<dynamic> get _box => Hive.box(HiveBoxes.examSessions);

  static String _key(int examNumber) => 'session_$examNumber';

  static Future<void> save(ExamSession session) {
    return _box.put(_key(session.examNumber), session.toJson());
  }

  static ExamSession? load(int examNumber) {
    final raw = _box.get(_key(examNumber));
    if (raw is Map) {
      return ExamSession.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  static Future<void> clear(int examNumber) {
    return _box.delete(_key(examNumber));
  }
}
