import 'dart:convert';

import 'package:get/get.dart';

import '../../../core/local_storage/user_status.dart';
import '../../../core/network/api_client.dart';
import '../models/announcement_model.dart';
import '../widgets/announcement_modal.dart';

class AnnouncementController extends GetxController {
  static AnnouncementController get to => Get.find<AnnouncementController>();

  RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;
  RxBool isLoading = false.obs;

  Future<void> checkAndShowUnreadModal() async {
    if (!UserStatus.getIsLoggedIn()) return;

    try {
      final response = await ApiClient.get('announcements/user/unread');

      if (response.statusCode != 200) return;

      final decoded = jsonDecode(response.body);
      if (decoded['success'] != true) return;

      final data = decoded['data'];
      if (data == null) return;

      final announcement = AnnouncementModel.fromJson(
        Map<String, dynamic>.from(data as Map),
      );

      if (announcement.id.isEmpty) return;

      if (Get.isDialogOpen == true) return;

      await Get.dialog(
        AnnouncementModal(announcement: announcement),
        barrierDismissible: false,
      );
    } catch (_) {
      // Fail silently on startup — user can still open archive
    }
  }

  Future<void> fetchAnnouncements() async {
    isLoading.value = true;

    try {
      final response = await ApiClient.get('announcements/user');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded['success'] == true) {
          final List<dynamic> dataList = decoded['data'] ?? [];
          announcements.value = dataList
              .map((json) => AnnouncementModel.fromJson(
                    Map<String, dynamic>.from(json as Map),
                  ))
              .toList();
        } else {
          announcements.clear();
        }
      } else {
        announcements.clear();
      }
    } catch (_) {
      announcements.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> dismissAnnouncement(String announcementId) async {
    try {
      final response = await ApiClient.post(
        'announcements/$announcementId/dismiss',
        body: {},
      );

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
