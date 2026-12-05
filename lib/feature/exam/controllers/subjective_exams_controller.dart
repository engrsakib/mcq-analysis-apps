import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../models/exam_list_model.dart';
import '../utils/exam_sort_utils.dart';

class SubjectiveExamsController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isLiveLoading = false.obs;
  RxList<ExamListModel> examList = <ExamListModel>[].obs;
  RxList<ExamListModel> liveExams = <ExamListModel>[].obs;
  RxString searchTerm = ''.obs;
  RxList<String> selectedSubjects = <String>[].obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    getExamList();
    fetchLiveSubjectiveExams();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> fetchLiveSubjectiveExams({String? examTypeId}) async {
    try {
      isLiveLoading.value = true;
      final typeQuery = examTypeId == null ? '' : '&exam_type_id=${Uri.encodeQueryComponent(examTypeId)}';
      final response = await ApiClient.get('exam/user?page=1&limit=20&isLive=true&excludeSubject=Model Test$typeQuery');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List data = responseData['data']['data'] ?? [];
        liveExams.value = sortExamsDescending(
          data
              .map((e) => ExamListModel.fromJson(e))
              .where((exam) => exam.isSubjectiveExam)
              .toList(),
        );
      } else {
        liveExams.clear();
      }
    } catch (_) {
      liveExams.clear();
    } finally {
      isLiveLoading.value = false;
    }
  }

  Future<void> refreshAll({String search = '', String? examTypeId}) async {
    await Future.wait([
      getExamList(search: search, examTypeId: examTypeId),
      fetchLiveSubjectiveExams(examTypeId: examTypeId),
    ]);
  }

  Future<void> getExamList({String search = '', String? examTypeId}) async {
    try {
      isLoading.value = true;
      final encodedSearch = Uri.encodeQueryComponent(search);
      final typeQuery = examTypeId == null ? '' : '&exam_type_id=${Uri.encodeQueryComponent(examTypeId)}';
      final response = await ApiClient.get('exam/user?page=1&limit=100&searchTerm=$encodedSearch&excludeSubject=Model Test$typeQuery');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List data = responseData['data']['data'];
        examList.value = sortExamsDescending(
          data
              .map((e) => ExamListModel.fromJson(e))
              .where((exam) => exam.isSubjectiveExam)
              .toList(),
        );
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

  void setSelectedSubjects(List<String> subjects) {
    selectedSubjects.assignAll(subjects);
  }

  void clearSubjectFilter() {
    selectedSubjects.clear();
  }

  List<ExamListModel> get filteredExams {
    var exams = examList.where((exam) => exam.isSubjectiveExam).toList();

    if (selectedSubjects.isNotEmpty) {
      final selected = selectedSubjects.toSet();
      exams = exams.where((exam) => selected.contains(exam.subject)).toList();
    }

    return sortExamsDescending(exams);
  }

  List<ExamListModel> get homePreviewExams {
    return sortExamsDescending(
      examList.where((exam) => exam.isSubjectiveExam).toList(),
    ).take(5).toList();
  }
}
