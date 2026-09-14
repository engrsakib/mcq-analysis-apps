import 'dart:async';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../models/study_plan_model.dart';

class StudyPlanController extends GetxController {
  RxList<StudyPlanModel> studyPlans = <StudyPlanModel>[].obs;
  RxBool isLoading = false.obs;
  RxInt currentPage = 1.obs;
  RxInt totalPages = 1.obs;
  RxString searchTerm = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    fetchStudyPlans();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> fetchStudyPlans({int page = 1, int limit = 20, String? search}) async {
    isLoading.value = true;

    try {
      final response = await ApiClient.get(
        'study-plan/user?page=$page&limit=$limit&searchTerm=${search ?? ''}',
      );

      print('Study plan response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);

        if (decodedData['success'] == true) {
          final List<dynamic> dataList = decodedData['data']['data'];
          studyPlans.value = dataList
              .map((json) => StudyPlanModel.fromJson(json))
              .toList();

          // update pagination info
          currentPage.value = decodedData['data']['meta']['page'] ?? 1;
          totalPages.value = decodedData['data']['meta']['totalPage'] ?? 1;
        } else {
          studyPlans.clear();
          print('API returned success: false');
        }
      } else {
        studyPlans.clear();
        print('Failed to fetch study plans. Status: ${response.statusCode}');
      }
    } catch (e) {
      studyPlans.clear();
      print('Error fetching study plans: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // search plans with debounce
  void searchPlans(String term) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchTerm.value = term;
      fetchStudyPlans(page: 1, search: term);
    });
  }

  // optional: load next page
  void loadNextPage() {
    if (currentPage.value < totalPages.value) {
      fetchStudyPlans(page: currentPage.value + 1, search: searchTerm.value);
    }
  }
}
