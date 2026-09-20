import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/SColor.dart';
import '../controllers/exam_controller.dart';
import '../models/exam_list_model.dart';
import '../screens/exam_taking_screen.dart';
import '../session/exam_cache_store.dart';
import '../utils/exam_network_utils.dart';
import '../widgets/exam_start_briefing_dialog.dart';

class ExamNavigationHelper {
  ExamNavigationHelper._();

  static void _showLoadingOverlay() {
    if (Get.isDialogOpen ?? false) return;
    Get.dialog(
      Center(
        child: CircularProgressIndicator(color: SColor.primary),
      ),
      barrierDismissible: false,
      barrierColor: Colors.black54,
    );
  }

  static void _closeLoadingOverlay() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  static Future<void> openExam(
    int examNumber, {
    ExamListModel? listItem,
    String? subtitle,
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
      final online = await ExamNetworkUtils.hasNetwork();
      if (!online && !ExamCacheStore.hasCache(examNumber)) {
        Get.snackbar(
          'Offline',
          'Connect once while online to download this exam before taking it offline.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      _showLoadingOverlay();
      final loaded = await controller.loadExamData(examNumber);
      _closeLoadingOverlay();

      if (!loaded || controller.exam == null) {
        Get.snackbar(
          'Error',
          'Failed to load exam data.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final exam = controller.exam!;
      final confirmed = await ExamStartBriefingDialog.show(
        exam: exam,
        listItem: listItem,
        subtitle: subtitle ?? listItem?.subject,
        isPracticeMode: controller.isPracticePhase.value ||
            (listItem?.isPracticeMode ?? false),
        isLateAttempt: controller.isLateAttempt.value,
      );

      if (!confirmed) {
        controller.cancelPreparedExam();
        return;
      }

      final started = await controller.beginExamSession();
      if (!started || controller.exam == null) {
        Get.snackbar(
          'Error',
          'Could not start exam session.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      Get.to(
        () => const ExamTakingScreen(),
        arguments: {'examNumber': examNumber},
      );
    } catch (_) {
      _closeLoadingOverlay();
      Get.snackbar(
        'Error',
        'Something went wrong.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
