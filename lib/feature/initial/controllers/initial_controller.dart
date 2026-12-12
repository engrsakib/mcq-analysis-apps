import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/const/string_const/app_links.dart';
import '../../../core/local_storage/user_status.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../announcements/controllers/announcement_controller.dart';
import '../../fcm_token_service.dart';
import '../../notifications/controllers/custom_notification_popup_controller.dart';
import '../../settings/controllers/user_info_controller.dart';

class InitialController extends GetxController {
  final PageController pageController = PageController();
  var currentIndex = 0.obs;
  var showLeaderboard = false.obs;
  final examFilterRequest = 0.obs;

  static const int examTabIndex = 1;
  static const int booksTabIndex = 3;
  static const int moreTabIndex = 4;

  void onPageChanged(int index) {
    currentIndex.value = index;
    if (index != moreTabIndex) {
      showLeaderboard.value = false;
    }
  }

  void onTap(int index) {
    if (index == examTabIndex) {
      if (currentIndex.value != examTabIndex) {
        pageController.jumpToPage(examTabIndex);
        currentIndex.value = examTabIndex;
      } else {
        examFilterRequest.value++;
      }
      return;
    }

    if (index == booksTabIndex) {
      openBooksExternalLink();
      return;
    }

    if (index != moreTabIndex) {
      showLeaderboard.value = false;
    }

    if (currentIndex.value == index) return;
    pageController.jumpToPage(index);
    currentIndex.value = index;
  }

  Future<void> openBooksExternalLink() async {
    final uri = Uri.parse(AppLinks.booksStore);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      SSnackbar.showError('Could not open the books page.');
    }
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
    _registerFcmIfLoggedIn();
    if (Get.isRegistered<AnnouncementController>()) {
      AnnouncementController.to.checkAndShowUnreadModal();
    }

    if (!Get.isRegistered<CustomNotificationPopupController>()) {
      Get.put(CustomNotificationPopupController(), permanent: true);
    }
    Get.find<CustomNotificationPopupController>().checkUnseenFromApi();
  }

  Future<void> _registerFcmIfLoggedIn() async {
    final accessToken = UserStatus.getAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) return;

    if (!Get.isRegistered<UserInfoController>()) {
      Get.put(UserInfoController());
    }
    await FcmTokenService.registerForLoggedInUser();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
