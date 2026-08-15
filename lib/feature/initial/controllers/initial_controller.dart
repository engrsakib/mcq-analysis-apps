import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../announcements/controllers/announcement_controller.dart';

class InitialController extends GetxController {
  final PageController pageController = PageController();
  var currentIndex = 0.obs;
  var showLeaderboard = false.obs;

  static const int examTabIndex = 1;
  static const int practiceTabIndex = examTabIndex;
  static const int booksTabIndex = 3;
  static const int moreTabIndex = 4;

  void onPageChanged(int index) {
    currentIndex.value = index;
    if (index != moreTabIndex) {
      showLeaderboard.value = false;
    }
  }

  void onTap(int index) {
    if (index != moreTabIndex) {
      showLeaderboard.value = false;
    }

    if (currentIndex.value == index) return;
    pageController.jumpToPage(index);
    currentIndex.value = index;
  }

  void openLeaderboard() {
    showLeaderboard.value = true;
    if (currentIndex.value != moreTabIndex) {
      pageController.jumpToPage(moreTabIndex);
      currentIndex.value = moreTabIndex;
    }
  }

  void closeLeaderboard() {
    showLeaderboard.value = false;
  }

  @override
  void onReady() {
    super.onReady();
    if (Get.isRegistered<AnnouncementController>()) {
      AnnouncementController.to.checkAndShowUnreadModal();
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
