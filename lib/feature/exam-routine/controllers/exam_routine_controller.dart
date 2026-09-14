import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../models/exam_routine_model.dart';

class ExamRoutineController extends GetxController {
  RxList<ExamRoutineModel> examRoutines = <ExamRoutineModel>[].obs;
  RxBool isLoading = false.obs;
  RxInt currentPage = 1.obs;
  RxInt totalPages = 1.obs;
  RxString searchTerm = ''.obs;
  Timer? _debounce;

  static const int homePreviewLimit = 5;

  @override
  void onInit() {
    super.onInit();
    fetchExamRoutines(limit: homePreviewLimit);
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> fetchExamRoutines({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    isLoading.value = true;

    try {
      final response = await ApiClient.get(
        'exam-routine/user?page=$page&limit=$limit&searchTerm=${search ?? ''}',
      );

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);

        if (decodedData['success'] == true) {
          final List<dynamic> dataList = decodedData['data']['data'];
          examRoutines.value = dataList
              .map((json) => ExamRoutineModel.fromJson(json))
              .toList();

          currentPage.value = decodedData['data']['meta']['page'] ?? 1;
          totalPages.value = decodedData['data']['meta']['totalPage'] ?? 1;
        } else {
          examRoutines.clear();
        }
      } else {
        examRoutines.clear();
      }
    } catch (_) {
      examRoutines.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchHomePreview() =>
      fetchExamRoutines(limit: homePreviewLimit);

  Future<void> fetchAllRoutines() =>
      fetchExamRoutines(page: 1, limit: 20, search: searchTerm.value);

  void searchRoutines(String term) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchTerm.value = term;
      fetchExamRoutines(page: 1, limit: 20, search: term);
    });
  }

  void loadNextPage() {
    if (currentPage.value < totalPages.value) {
      fetchExamRoutines(
        page: currentPage.value + 1,
        limit: 20,
        search: searchTerm.value,
      );
    }
  }
}
