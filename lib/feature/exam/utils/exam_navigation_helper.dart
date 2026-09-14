import 'package:get/get.dart';

import '../controllers/exam_controller.dart';
import '../models/exam_list_model.dart';
import '../screens/exam_taking_screen.dart';

class ExamNavigationHelper {
  ExamNavigationHelper._();

  static Future<void> openExam(
    int examNumber, {
    ExamListModel? listItem,
  }) async {
    if (listItem != null &&
        !listItem.is_Started &&
        !listItem.isPracticeMode) {
      Get.snackbar(
        'Not Available',
        'Exam has not started yet. Please wait for the start time.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final controller = Get.isRegistered<ExamController>()
        ? Get.find<ExamController>()
        : Get.put(ExamController());

    try {
      await controller.fetchExam(examNumber);
      if (controller.exam != null) {
        Get.to(
          () => const ExamTakingScreen(),
          arguments: {'examNumber': examNumber},
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to load exam data.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Error',
        'Something went wrong.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
