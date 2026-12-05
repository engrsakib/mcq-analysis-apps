import 'dart:async';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../models/exam_list_model.dart';
import '../utils/exam_sort_utils.dart';

class ExamsController extends GetxController {

  RxBool isLoading = false.obs;
  RxList<ExamListModel> examList = <ExamListModel>[].obs;
  RxString searchTerm = ''.obs;
  Timer? _debounce;

  @override
  onInit() {
    super.onInit();
    getExamList();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> getExamList ({String search = '', String? examTypeId}) async {
    try{
      isLoading.value = true;
      final encodedSearch = Uri.encodeQueryComponent(search);
      final typeQuery = examTypeId == null ? '' : '&exam_type_id=${Uri.encodeQueryComponent(examTypeId)}';
      final response = await ApiClient.get('exam/user?page=1&limit=100&searchTerm=$encodedSearch&subject=Model Test$typeQuery');

      print('Response status code for exam list: ${response.statusCode}');

      if(response.statusCode == 200){
        final responseData = jsonDecode(response.body);
        List data = responseData['data']['data'];
        examList.value = sortExamsDescending(
          data.map((e) => ExamListModel.fromJson(e)).toList(),
        );
        print('Fetched ${examList.length} exams.');
      } else {
        examList.clear();
        print('Failed to fetch exam list. Status code: ${response.statusCode}');
      }

    }catch(e){
      examList.clear();
      print("Error fetching exam list: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void searchExams(String term) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchTerm.value = term;
      getExamList(search: term);
    });
  }
}
