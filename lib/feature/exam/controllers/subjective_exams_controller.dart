import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../models/exam_list_model.dart';

class SubjectiveExamsController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<ExamListModel> examList = <ExamListModel>[].obs;
  RxString searchTerm = ''.obs;
  RxString selectedSubject = 'All'.obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    getExamList();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> getExamList({String search = ''}) async {
    try {
      isLoading.value = true;
      final encodedSearch = Uri.encodeQueryComponent(search);
      final response = await ApiClient.get(
        'exam/user?page=1&limit=100&searchTerm=$encodedSearch&excludeSubject=Model Test',
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List data = responseData['data']['data'];
        examList.value = data.map((e) => ExamListModel.fromJson(e)).toList();
      } else {
        examList.clear();
      }
    } catch (_) {
      examList.clear();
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

  void setSubjectFilter(String subject) {
    selectedSubject.value = subject;
  }

  List<String> get availableSubjects {
    final subjects = examList
        .map((exam) => exam.subject.trim())
        .where((subject) => subject.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['All', ...subjects];
  }

  List<ExamListModel> get filteredExams {
    var exams = examList.toList();

    if (selectedSubject.value != 'All') {
      exams = exams.where((exam) => exam.subject == selectedSubject.value).toList();
    }

    return exams;
  }

  List<ExamListModel> get homePreviewExams {
    return examList
        .where((exam) => exam.isCompleted || exam.isSubmitted)
        .take(5)
        .toList();
  }
}
