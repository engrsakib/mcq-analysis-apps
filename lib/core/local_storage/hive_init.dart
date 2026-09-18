import 'package:hive_flutter/hive_flutter.dart';

import 'hive_boxes.dart';

class HiveInit {
  HiveInit._();

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<dynamic>(HiveBoxes.examCache),
      Hive.openBox<dynamic>(HiveBoxes.examSessions),
      Hive.openBox<dynamic>(HiveBoxes.pendingSubmissions),
      Hive.openBox<dynamic>(HiveBoxes.pendingActivities),
    ]);
  }
}
