import 'package:get/get.dart';

import '../services/activity_log_api.dart';

class ActivityLogController extends GetxController {
  final items = <ActivityLogEntry>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;

  var page = 1;
  var totalPages = 1;
  final limit = 20;

  var selectedAction = ''.obs;
  var dateFrom = ''.obs;
  var dateTo = ''.obs;

  @override
  void onInit() {
    super.onInit();
    refreshLogs();
  }

  Future<void> refreshLogs() async {
    page = 1;
    isLoading.value = true;
    try {
      final result = await ActivityLogApi.fetchMyLogs(
        page: page,
        limit: limit,
        action: selectedAction.value.isEmpty ? null : selectedAction.value,
        dateFrom: dateFrom.value.isEmpty ? null : dateFrom.value,
        dateTo: dateTo.value.isEmpty ? null : dateTo.value,
      );
      items.assignAll(result.items);
      totalPages = result.meta.totalPages;
    } catch (e) {
      items.clear();
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || page >= totalPages) return;
    isLoadingMore.value = true;
    try {
      page += 1;
      final result = await ActivityLogApi.fetchMyLogs(
        page: page,
        limit: limit,
        action: selectedAction.value.isEmpty ? null : selectedAction.value,
        dateFrom: dateFrom.value.isEmpty ? null : dateFrom.value,
        dateTo: dateTo.value.isEmpty ? null : dateTo.value,
      );
      items.addAll(result.items);
      totalPages = result.meta.totalPages;
    } catch (_) {
      page -= 1;
    } finally {
      isLoadingMore.value = false;
    }
  }

  void setActionFilter(String? action) {
    selectedAction.value = action ?? '';
    refreshLogs();
  }

  void setDateFrom(String value) {
    dateFrom.value = value;
    refreshLogs();
  }

  void setDateTo(String value) {
    dateTo.value = value;
    refreshLogs();
  }
}
