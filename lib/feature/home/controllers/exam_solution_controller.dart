import 'dart:async';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../models/exam_solution_model.dart';

class ExamSolutionController extends GetxController {
  RxList<ExamSolutionModel> examSolutions = <ExamSolutionModel>[].obs;
  RxBool isLoading = false.obs;
  RxInt currentPage = 1.obs;
  RxInt totalPages = 1.obs;
  RxString searchTerm = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    fetchExamSolutions();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> fetchExamSolutions({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    isLoading.value = true;

    try {
      final response = await ApiClient.get(
        'exam-solution/user?page=$page&limit=$limit&searchTerm=${search ?? ''}',
      );

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);

        if (decodedData['success'] == true) {
          final List<dynamic> dataList = decodedData['data']['data'];
          examSolutions.value = dataList
              .map((json) => ExamSolutionModel.fromJson(json))
              .toList();

          currentPage.value = decodedData['data']['meta']['page'] ?? 1;
          totalPages.value = decodedData['data']['meta']['totalPage'] ?? 1;
        } else {
          examSolutions.clear();
        }
      } else {
        examSolutions.clear();
      }
    } catch (e) {
      examSolutions.clear();
    } finally {
      isLoading.value = false;
    }
  }

  void searchExamSolutions(String term) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchTerm.value = term;
      fetchExamSolutions(page: 1, search: term);
    });
  }

  void loadNextPage() {
    if (currentPage.value < totalPages.value) {
      fetchExamSolutions(
        page: currentPage.value + 1,
        search: searchTerm.value,
      );
    }
  }
}
