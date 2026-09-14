import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:mcqanalysis/core/local_storage/user_status.dart';
import 'package:mcqanalysis/feature/exam/models/upcomming_exam_list_model.dart';
import 'package:mcqanalysis/feature/settings/controllers/user_info_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/const/string_const/api_endpoint.dart';
import '../models/exam_model.dart';
import '../models/exam_list_model.dart';
import '../screens/exam_result_screen.dart';
import '../utils/exam_score_calculator.dart';
import '../utils/exam_sort_utils.dart';
import '../utils/mcq_answer_utils.dart';

class ExamController extends GetxController {
  ExamModel? exam;
  var isLoading = true.obs;
  var currentQuestionIndex = 0.obs;
  var remainingSeconds = 0.obs;

  /// answers: question index -> selected answer (String for mcq/written)
  Map<int, dynamic> answers = {};
  RxList<UpcomingExamData> upcomingExams = <UpcomingExamData>[].obs;
  RxList<ExamListModel> liveExams = <ExamListModel>[].obs;
  RxBool isLiveLoading = false.obs;

  Timer? timer;

  @override
  onInit() {
    super.onInit();
    fetchUpcommingExam();
    fetchLiveExams();
  }

  // ── FETCH EXAM ───────────────────────────────────────────────────────────
  Future<void> fetchExam(int examNumber) async {

    try {
      isLoading.value = true;
      currentQuestionIndex.value = 0;
      answers.clear();
      exam = null; // Explicitly clear old exam state

      final response = await ApiClient.get(
        'exam/user/$examNumber',
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final examJson = responseData['data'];
        exam = ExamModel.fromJson(examJson);
        remainingSeconds.value = exam!.durationMinutes * 60;
        startTimer();
        print('Exam fetched: ${exam!.examName}, Questions: ${exam!.questions.length}');
      } else {
        Get.snackbar("Error", "Failed to load exam");
      }
    } catch (e) {
      print("Fetch exam error: $e");
      Get.snackbar("Error", "Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchUpcommingExam() async {
    try {
      isLoading.value = true;

      // UI clean up
      currentQuestionIndex.value = 0;
      answers.clear();
      exam = null; // Explicitly clear old exam state

      final response = await ApiClient.get(
        'exam/upcoming?subject=Model Test',
      );

      final responseData = jsonDecode(response.body);
      print('Fetch upcoming exams response: ${response.statusCode} | $responseData');

      if (response.statusCode == 200) {
        // ১. পুরো রেসপন্সটাকে মডেলে কনভার্ট করা সবচেয়ে নিরাপদ পদ্ধতি
        final examModel = UpcommingExamListModel.fromJson(responseData);

        // ২. আপনার JSON অনুযায়ী ডাটা আছে model -> data -> examList (বা data) এর ভেতর
        if (examModel.data != null && examModel.data!.examList != null) {
          upcomingExams.assignAll(
            sortUpcomingExamsDescending(examModel.data!.examList!),
          );
          print('Upcoming exams fetched: ${upcomingExams.length}');
        }
      } else {
        Get.snackbar("Error", "Failed to load exam");
      }
    } catch (e) {
      print("Fetch exam error: $e");
      Get.snackbar("Error", "Server error: ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchLiveExams() async {
    try {
      isLiveLoading.value = true;

      final response = await ApiClient.get(
        'exam/user?page=1&limit=20&isLive=true&subject=Model Test',
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List data = responseData['data']['data'] ?? [];
        liveExams.value = sortExamsDescending(
          data.map((e) => ExamListModel.fromJson(e)).toList(),
        );
        print('Live exams fetched: ${liveExams.length}');
      } else {
        liveExams.clear();
        print('Failed to fetch live exams. Status: ${response.statusCode}');
      }
    } catch (e) {
      liveExams.clear();
      print('Fetch live exams error: $e');
    } finally {
      isLiveLoading.value = false;
    }
  }

  // ── TIMER ────────────────────────────────────────────────────────────────
  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        submitExam(autoSubmit: true);
      }
    });
  }

  // ── ANSWER SELECTION ─────────────────────────────────────────────────────
  void selectMcq(int index, String option) {
    answers[index] = normalizeMcqText(option);
    update();
  }

  void writeAnswer(int index, String text) {
    answers[index] = normalizeMcqText(text);
    update();
  }

    // ── SUBMIT ───────────────────────────────────────────────────────────────
  Future<void> submitExam({bool autoSubmit = false}) async {
    print('[ExamController] submitExam called | autoSubmit=$autoSubmit');

    if (exam == null) {
      print('[ExamController] submitExam aborted: exam is null');
      Get.snackbar(
        'Error',
        'Exam data is not loaded. Please reopen the exam.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    UserInfoController userInfoController;
    if (Get.isRegistered<UserInfoController>()) {
      userInfoController = Get.find<UserInfoController>();
      print('[ExamController] UserInfoController found via Get.find');
    } else {
      userInfoController = Get.put(UserInfoController());
      print('[ExamController] UserInfoController was missing — registered via Get.put');
    }

    if (userInfoController.userInfoList.isEmpty) {
      print('[ExamController] submitExam aborted: userInfoList is empty — fetching profile');
      await userInfoController.fetchUserInfo();
    }

    if (userInfoController.userInfoList.isEmpty) {
      print('[ExamController] submitExam aborted: user profile still unavailable');
      Get.snackbar(
        'Error',
        'User profile not loaded. Please try again from Settings.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    timer?.cancel();
    print('[ExamController] submitExam proceeding | examNumber=${exam!.examNumber}');

    final result = ExamScoreCalculator.calculate(
      questions: exam!.questions,
      answers: answers,
      negativeMarkPerWrong: exam!.negativeMarks,
      totalScore: exam!.totalMarks,
    );

    final payload = {
      "student_name": userInfoController.userInfoList.first.name,
      "student_phone": userInfoController.userInfoList.first.phoneNumber,
      "exam_number": exam!.examNumber,
      "total_score": result.totalScore,
      "score": result.finalScore,
      "totalQuestions": result.totalQuestions,
      "correctAnswers": result.correctAnswers,
      "wrongAnswers": result.wrongAnswers,
      "unanswered": result.unanswered,
      "is_cheated": false,
      "is_on_time": !autoSubmit,
      "writtenExam": [],
    };

    print("SUBMIT PAYLOAD => $payload");

    try {
      isLoading.value = true;
      print('[ExamController] Calling ApiClient.post results/ ...');

      final response = await ApiClient.post(
        'results/',
        body: payload,
      );

      print('[ExamController] Submit response: ${response.statusCode} | ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        // ✅ Navigate to result screen
        Get.off(
              () => ExamResultScreen(),
          arguments: {
            'exam': exam!,
            'answers': Map<int, dynamic>.from(answers),
            'correctAnswers': result.correctAnswers,
            'wrongAnswers': result.wrongAnswers,
            'unanswered': result.unanswered,
            'score': result.finalScore,
            'total_score': result.totalScore,
            'raw_marks': result.rawMarks,
            'negative_mark_per_wrong': result.negativeMarkPerWrong,
            'total_deduction': result.totalDeduction,
            'is_on_time': !autoSubmit,
          },
        );
      } else {
        Get.snackbar(
          "Error",
          "Failed to submit exam (${response.statusCode})",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e, stackTrace) {
      print('[ExamController] Submit exam error: $e');
      print('[ExamController] Stack trace: $stackTrace');

      Get.snackbar(
        "Error",
        "Something went wrong while submitting",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }
}
