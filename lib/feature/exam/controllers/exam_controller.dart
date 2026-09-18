import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mcqanalysis/feature/exam/models/upcomming_exam_list_model.dart';
import 'package:mcqanalysis/feature/settings/controllers/user_info_controller.dart';
import '../../../core/network/api_client.dart';
import '../models/exam_model.dart';
import '../models/exam_list_model.dart';
import '../offline/offline_submission_queue.dart';
import '../offline/pending_exam_submission.dart';
import '../screens/exam_result_screen.dart';
import '../session/exam_cache_store.dart';
import '../session/exam_session.dart';
import '../session/exam_session_store.dart';
import '../session/exam_session_timing.dart';
import '../services/exam_activity_sync_service.dart';
import '../services/exam_proctoring_service.dart';
import '../utils/exam_network_utils.dart';
import '../utils/exam_score_calculator.dart';
import '../utils/exam_sort_utils.dart';
import '../utils/mcq_answer_utils.dart';

class ExamController extends GetxController {
  ExamModel? exam;
  ExamSession? session;
  var isLoading = true.obs;
  var currentQuestionIndex = 0.obs;
  var remainingSeconds = 0.obs;
  var isCheated = false.obs;
  var loadedFromOfflineCache = false.obs;
  var isLateAttempt = false.obs;

  Map<int, dynamic> answers = {};
  RxList<UpcomingExamData> upcomingExams = <UpcomingExamData>[].obs;
  RxList<ExamListModel> liveExams = <ExamListModel>[].obs;
  RxBool isLiveLoading = false.obs;

  Timer? timer;
  Timer? _persistDebounce;
  bool _submitInProgress = false;

  DateTime? _inactiveSince;

  @override
  onInit() {
    super.onInit();
    fetchUpcommingExam();
    fetchLiveExams();
  }

  Future<void> fetchExam(int examNumber) async {
    try {
      timer?.cancel();
      isLoading.value = true;
      currentQuestionIndex.value = 0;
      answers.clear();
      exam = null;
      session = null;
      isCheated.value = false;
      loadedFromOfflineCache.value = false;
      isLateAttempt.value = false;
      _submitInProgress = false;

      final online = await ExamNetworkUtils.hasNetwork();

      if (online) {
        final response = await ApiClient.get('exam/user/$examNumber');

        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          final examJson = Map<String, dynamic>.from(responseData['data']);
          await ExamCacheStore.saveExamJson(examNumber, examJson);
          exam = ExamModel.fromJson(examJson);
          if (!await _beginOrRestoreSession(exam!)) {
            exam = null;
            return;
          }
          startTimer();
        } else {
          Get.snackbar("Error", "Failed to load exam");
        }
      } else {
        await _loadExamFromCache(examNumber);
      }
    } on DioException {
      await _loadExamFromCache(examNumber);
    } catch (e) {
      print("Fetch exam error: $e");
      final cached = await _loadExamFromCache(examNumber, silent: true);
      if (!cached) {
        Get.snackbar("Error", "Something went wrong");
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> _loadExamFromCache(int examNumber, {bool silent = false}) async {
    final cached = ExamCacheStore.getExamJson(examNumber);
    if (cached == null) {
      if (!silent) {
        Get.snackbar(
          'Offline',
          'No cached exam. Open this exam once while online.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return false;
    }
    exam = ExamModel.fromJson(cached);
    loadedFromOfflineCache.value = true;
    if (!await _beginOrRestoreSession(exam!)) {
      exam = null;
      return false;
    }
    startTimer();
    return true;
  }

  /// Returns false only when no personal attempt time remains.
  Future<bool> _beginOrRestoreSession(ExamModel loadedExam) async {
    final now = DateTime.now().toUtc();
    isLateAttempt.value = ExamSessionTiming.isLateAttempt(
      now: now,
      exam: loadedExam,
    );

    final existing = ExamSessionStore.load(loadedExam.examNumber);
    if (existing != null) {
      final remaining = ExamSessionTiming.effectiveRemainingSeconds(
        now: now,
        startedAt: existing.startedAtDate,
        exam: loadedExam,
      );
      if (remaining > 0) {
        session = existing;
        isCheated.value = existing.isCheated;
        answers.clear();
        existing.answers.forEach((key, value) {
          final index = int.tryParse(key);
          if (index != null) {
            answers[index] = value;
          }
        });
        _syncRemainingFromSession();
        isLateAttempt.value = ExamSessionTiming.isLateAttempt(
          now: now,
          exam: loadedExam,
        );
        return true;
      }
      await ExamSessionStore.clear(loadedExam.examNumber);
    }

    final started = DateTime.now().toUtc();
    final personalDeadline =
        ExamSessionTiming.personalDeadlineAt(started, loadedExam);
    final windowEnd = ExamSessionTiming.windowEndAt(loadedExam);

    session = ExamSession(
      examNumber: loadedExam.examNumber,
      startedAt: started.toIso8601String(),
      deadlineAt: personalDeadline.toIso8601String(),
      windowEndAt: windowEnd.toIso8601String(),
    );
    await ExamSessionStore.save(session!);
    unawaited(
      ExamActivitySyncService.recordExamStartedOrQueue(
        examNumber: loadedExam.examNumber,
        sessionStartedAt: session!.startedAt,
      ),
    );

    _syncRemainingFromSession();
    if (remainingSeconds.value <= 0) {
      await ExamSessionStore.clear(loadedExam.examNumber);
      session = null;
      Get.snackbar(
        'No time left',
        'Your attempt time for this exam has expired.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    return true;
  }

  void _syncRemainingFromSession() {
    if (exam == null || session == null) return;
    remainingSeconds.value = ExamSessionTiming.effectiveRemainingSeconds(
      now: DateTime.now().toUtc(),
      startedAt: session!.startedAtDate,
      exam: exam!,
    );
  }

  void startTimer() {
    timer?.cancel();
    _syncRemainingFromSession();
    if (remainingSeconds.value <= 0) {
      return;
    }

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final before = remainingSeconds.value;
      _syncRemainingFromSession();
      if (before > 0 && remainingSeconds.value <= 0) {
        timer?.cancel();
        submitExam(autoSubmit: true);
      }
    });
  }

  void _schedulePersistSession() {
    _persistDebounce?.cancel();
    _persistDebounce = Timer(const Duration(milliseconds: 400), () {
      _persistSessionNow();
    });
  }

  Future<void> _persistSessionNow() async {
    final current = session;
    if (current == null) return;
    current.isCheated = isCheated.value;
    current.answers = {
      for (final entry in answers.entries) '${entry.key}': entry.value,
    };
    await ExamSessionStore.save(current);
  }

  void onAppLifecycleState(String state) {
    if (exam == null || session == null || isCheated.value) return;

    if (state == 'inactive') {
      _inactiveSince ??= DateTime.now();
      return;
    }

    if (state == 'paused' || state == 'hidden' || state == 'detached') {
      _recordCheat('app_background');
      return;
    }

    if (state == 'resumed' && _inactiveSince != null) {
      final elapsed = DateTime.now().difference(_inactiveSince!);
      _inactiveSince = null;
      if (elapsed.inSeconds >= 2) {
        _recordCheat('focus_lost');
      }
    }
  }

  void onNavigationViolation() {
    _recordCheat('navigation');
  }

  void _recordCheat(String type) {
    if (isCheated.value || exam == null || session == null) return;

    isCheated.value = true;
    final at = ExamProctoringService.isoNow();
    session!.isCheated = true;
    session!.cheatEvents.add(ProctoringEventRecord(type: type, at: at));
    _persistSessionNow();

    ExamProctoringService.sendEvent(
      examNumber: exam!.examNumber,
      eventType: type,
      occurredAt: at,
    );

    update();
  }

  void selectMcq(int index, String option) {
    if (isCheated.value) return;
    answers[index] = normalizeMcqText(option);
    _schedulePersistSession();
    update();
  }

  void writeAnswer(int index, String text) {
    if (isCheated.value) return;
    answers[index] = normalizeMcqText(text);
    _schedulePersistSession();
    update();
  }

  Future<void> submitExam({bool autoSubmit = false}) async {
    if (_submitInProgress) {
      return;
    }

    if (exam == null || session == null) {
      Get.snackbar(
        'Error',
        'Exam data is not loaded. Please reopen the exam.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _submitInProgress = true;

    UserInfoController userInfoController;
    if (Get.isRegistered<UserInfoController>()) {
      userInfoController = Get.find<UserInfoController>();
    } else {
      userInfoController = Get.put(UserInfoController());
    }

    if (userInfoController.userInfoList.isEmpty) {
      await userInfoController.fetchUserInfo();
    }

    if (userInfoController.userInfoList.isEmpty) {
      _submitInProgress = false;
      Get.snackbar(
        'Error',
        'User profile not loaded. Please try again from Settings.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    timer?.cancel();

    final result = ExamScoreCalculator.calculate(
      questions: exam!.questions,
      answers: answers,
      negativeMarkPerWrong: exam!.negativeMarks,
      totalScore: exam!.totalMarks,
    );

    final submitAt = DateTime.now().toUtc();
    final onTime = ExamSessionTiming.isOnTimeAt(
      submitAt: submitAt,
      startedAt: session!.startedAtDate,
      exam: exam!,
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
      "is_cheated": isCheated.value,
      "is_on_time": onTime && !isLateAttempt.value,
      "clientSubmittedAt": submitAt.toIso8601String(),
      "sessionStartedAt": session!.startedAt,
      "proctoringEvents": session!.proctoringPayload(),
      "writtenExam": [],
    };

    final resultArgs = {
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
      'is_on_time': onTime && !isCheated.value,
      'is_cheated': isCheated.value,
      'submitted_offline': false,
    };

    try {
      isLoading.value = true;
      final response = await ApiClient.post('results/', body: payload);

      if (response.statusCode == 200 || response.statusCode == 201) {
        await ExamSessionStore.clear(exam!.examNumber);
        Get.off(() => ExamResultScreen(), arguments: resultArgs);
      } else {
        _submitInProgress = false;
        Get.snackbar(
          "Error",
          "Failed to submit exam (${response.statusCode})",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on DioException {
      await _enqueueOfflineSubmit(payload, submitAt, resultArgs);
    } catch (e) {
      print('[ExamController] Submit exam error: $e');
      await _enqueueOfflineSubmit(payload, submitAt, resultArgs);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _enqueueOfflineSubmit(
    Map<String, dynamic> payload,
    DateTime submitAt,
    Map<String, dynamic> resultArgs,
  ) async {
    final phone = payload['student_phone']?.toString() ?? '';
    final examNumber = exam!.examNumber;
    final sessionStart = session!.startedAt;
    final id = '${examNumber}_${phone}_$sessionStart';
    final offlinePayload = Map<String, dynamic>.from(payload)
      ..['submittedOffline'] = true;

    await OfflineSubmissionQueue.enqueue(
      PendingExamSubmission(
        id: id,
        payload: offlinePayload,
        clientSubmittedAt: submitAt.toIso8601String(),
        sessionStartedAt: sessionStart,
      ),
    );

    resultArgs['submitted_offline'] = true;
    await ExamSessionStore.clear(examNumber);

    Get.off(
      () => ExamResultScreen(),
      arguments: resultArgs,
    );

    Get.snackbar(
      'Saved offline',
      'Your answers were saved locally and will sync when you are back online.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 5),
    );
  }

  Future<void> fetchUpcommingExam() async {
    try {
      isLoading.value = true;
      currentQuestionIndex.value = 0;
      answers.clear();
      exam = null;

      final response = await ApiClient.get(
        'exam/upcoming?subject=Model Test',
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final examModel = UpcommingExamListModel.fromJson(responseData);

        if (examModel.data != null && examModel.data!.examList != null) {
          upcomingExams.assignAll(
            sortUpcomingExamsAscending(examModel.data!.examList!),
          );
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
      } else {
        liveExams.clear();
      }
    } catch (e) {
      liveExams.clear();
      print('Fetch live exams error: $e');
    } finally {
      isLiveLoading.value = false;
    }
  }

  @override
  void onClose() {
    timer?.cancel();
    _persistDebounce?.cancel();
    super.onClose();
  }
}

