import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mcqanalysis/feature/exam/models/upcomming_exam_list_model.dart';
import 'package:mcqanalysis/feature/settings/controllers/user_info_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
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
  var isPracticePhase = false.obs;

  Map<int, dynamic> answers = {};
  RxList<UpcomingExamData> upcomingExams = <UpcomingExamData>[].obs;
  RxList<ExamListModel> liveExams = <ExamListModel>[].obs;
  RxBool isLiveLoading = false.obs;

  Timer? timer;
  Timer? _persistDebounce;
  bool _submitInProgress = false;
  String? _awayStartedAtIso;

  @override
  onInit() {
    super.onInit();
    fetchUpcommingExam();
    fetchLiveExams();
  }

  void _resetBeforeLoad() {
    timer?.cancel();
    currentQuestionIndex.value = 0;
    answers.clear();
    exam = null;
    session = null;
    isCheated.value = false;
    loadedFromOfflineCache.value = false;
    isLateAttempt.value = false;
    isPracticePhase.value = false;
    _submitInProgress = false;
    _awayStartedAtIso = null;
  }

  /// Loads exam JSON only — no session or countdown until [beginExamSession].
  Future<bool> loadExamData(int examNumber) async {
    try {
      _resetBeforeLoad();

      final online = await ExamNetworkUtils.hasNetwork();

      if (online) {
        final response = await ApiClient.get('exam/user/$examNumber');

        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          final examJson = Map<String, dynamic>.from(responseData['data']);
          await ExamCacheStore.saveExamJson(examNumber, examJson);
          exam = ExamModel.fromJson(examJson);
          _syncExamPhase(DateTime.now().toUtc());
          return true;
        }
        Get.snackbar('Error', 'Failed to load exam');
        return false;
      }

      return await _loadExamDataFromCache(examNumber);
    } on DioException {
      return await _loadExamDataFromCache(examNumber);
    } catch (e) {
      print('Load exam error: $e');
      return await _loadExamDataFromCache(examNumber, silent: true);
    }
  }

  Future<bool> beginExamSession() async {
    final loaded = exam;
    if (loaded == null) return false;
    if (!await _beginOrRestoreSession(loaded)) {
      exam = null;
      session = null;
      return false;
    }
    startTimer();
    return true;
  }

  void cancelPreparedExam() {
    timer?.cancel();
    exam = null;
    session = null;
    answers.clear();
    currentQuestionIndex.value = 0;
    isCheated.value = false;
    remainingSeconds.value = 0;
    _awayStartedAtIso = null;
  }

  Future<void> fetchExam(int examNumber) async {
    if (await loadExamData(examNumber)) {
      await beginExamSession();
    }
  }

  Future<bool> _loadExamDataFromCache(
    int examNumber, {
    bool silent = false,
  }) async {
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
    _syncExamPhase(DateTime.now().toUtc());
    return true;
  }

  Future<bool> _beginOrRestoreSession(ExamModel loadedExam) async {
    final now = DateTime.now().toUtc();
    _syncExamPhase(now);

    final existing = ExamSessionStore.load(loadedExam.examNumber);
    if (existing != null) {
      session = existing;
      isCheated.value = existing.isCheated;
      answers.clear();
      existing.answers.forEach((key, value) {
        final index = int.tryParse(key);
        if (index != null) {
          answers[index] = value;
        }
      });
      _syncOfficialCountdown(now);
      _hydrateOpenAwayFromSession();
      return true;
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

    _syncOfficialCountdown(now);
    return true;
  }

  void _syncExamPhase(DateTime now) {
    if (exam == null) return;
    isPracticePhase.value = ExamSessionTiming.isPracticePhase(
      now: now,
      exam: exam!,
    );
    isLateAttempt.value =
        isPracticePhase.value ||
        ExamSessionTiming.isLateAttempt(now: now, exam: exam!);
  }

  void _syncOfficialCountdown([DateTime? now]) {
    if (exam == null) return;
    final instant = (now ?? DateTime.now()).toUtc();
    remainingSeconds.value = ExamSessionTiming.officialWindowRemainingSeconds(
      now: instant,
      exam: exam!,
    );
    _syncExamPhase(instant);
  }

  void startTimer() {
    timer?.cancel();
    _syncOfficialCountdown();

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _syncOfficialCountdown();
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
    if (exam == null || session == null) return;

    if (state == 'paused' || state == 'hidden' || state == 'detached') {
      _startAway('app_background');
      return;
    }

    if (state == 'resumed') {
      _endAway();
    }
  }

  void _hydrateOpenAwayFromSession() {
    final events = session?.cheatEvents;
    if (events == null || events.isEmpty) {
      _awayStartedAtIso = null;
      return;
    }

    final last = events.last;
    if (last.endedAt == null && last.type == 'app_background') {
      _awayStartedAtIso = last.at;
      return;
    }

    _awayStartedAtIso = null;
  }

  void _startAway(String type) {
    if (exam == null || session == null || _awayStartedAtIso != null) return;

    if (!isCheated.value) {
      isCheated.value = true;
      session!.isCheated = true;
    }

    final at = ExamProctoringService.isoNow();
    _awayStartedAtIso = at;
    session!.cheatEvents.add(ProctoringEventRecord(type: type, at: at));
    _persistSessionNow();

    ExamProctoringService.sendEvent(
      examNumber: exam!.examNumber,
      eventType: type,
      occurredAt: at,
    );

    update();
  }

  void _endAway({String? endedAt}) {
    final started = _awayStartedAtIso;
    if (started == null || exam == null || session == null) return;

    final ended = endedAt ?? ExamProctoringService.isoNow();
    _awayStartedAtIso = null;

    final events = session!.cheatEvents;
    for (var i = events.length - 1; i >= 0; i--) {
      if (events[i].at == started && events[i].endedAt == null) {
        events[i] = ProctoringEventRecord(
          type: events[i].type,
          at: events[i].at,
          endedAt: ended,
        );
        break;
      }
    }
    _persistSessionNow();

    ExamProctoringService.sendEvent(
      examNumber: exam!.examNumber,
      eventType: 'app_background',
      occurredAt: started,
      endedAt: ended,
    );
  }

  /// Records a proctoring violation but keeps the student on the exam screen.
  void markProctoringViolation(String type) {
    _recordCheat(type);
  }

  Future<void> leaveExamAsCheated() async {
    if (!isCheated.value) {
      _recordCheat('navigation');
    }
    timer?.cancel();
    Get.back();
  }

  void leaveExamWithoutCheat() {
    timer?.cancel();
    Get.back();
  }

  void _recordCheat(String type) {
    if (exam == null || session == null) return;
    if (type == 'app_background') {
      _startAway(type);
      return;
    }

    if (!isCheated.value) {
      isCheated.value = true;
      session!.isCheated = true;
    }

    final at = ExamProctoringService.isoNow();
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
    answers[index] = normalizeMcqText(option);
    _schedulePersistSession();
    update();
  }

  void writeAnswer(int index, String text) {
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

    _endAway();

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
      "is_on_time": onTime && !isLateAttempt.value && !isPracticePhase.value,
      "clientSubmittedAt": submitAt.toIso8601String(),
      "sessionStartedAt": session!.startedAt,
      "proctoringEvents": session!.proctoringPayload(),
      "writtenExam": [],
      "answers": [
        for (var i = 0; i < exam!.questions.length; i++)
          {
            "questionId": exam!.questions[i].questionId,
            "submittedAnswer": answers[i],
          }
      ],
      "source": "app",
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

    var navigatedToResult = false;
    try {
      final response = await ApiClient.post('results/', body: payload);

      if (response.statusCode == 200 || response.statusCode == 201) {
        await ExamSessionStore.clear(exam!.examNumber);
        navigatedToResult = true;
        Get.off(() => ExamResultScreen(), arguments: resultArgs);
        return;
      }

      Get.snackbar(
        'Error',
        'Failed to submit exam (${response.statusCode})',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on DioException catch (e) {
      if (await ExamNetworkUtils.hasNetwork()) {
        Get.snackbar(
          'Error',
          e.message ?? 'Could not submit exam. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        navigatedToResult = true;
        await _enqueueOfflineSubmit(payload, submitAt, resultArgs);
      }
    } catch (e) {
      final message = e.toString();
      print('[ExamController] Submit exam error: $e');

      final alreadySubmitted = message.contains('409') &&
          message.toLowerCase().contains('already submitted');
      if (alreadySubmitted) {
        await ExamSessionStore.clear(exam!.examNumber);
        navigatedToResult = true;
        Get.off(() => ExamResultScreen(), arguments: resultArgs);
        return;
      }

      if (await ExamNetworkUtils.hasNetwork()) {
        Get.snackbar(
          'Error',
          'Could not submit exam. Check your connection and try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        navigatedToResult = true;
        await _enqueueOfflineSubmit(payload, submitAt, resultArgs);
      }
    } finally {
      if (!navigatedToResult) {
        _submitInProgress = false;
        startTimer();
      }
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

  Future<void> fetchUpcommingExam({String? examTypeId}) async {
    try {
      isLoading.value = true;
      currentQuestionIndex.value = 0;
      answers.clear();
      exam = null;

      final typeQuery = examTypeId == null ? '' : '&exam_type_id=${Uri.encodeQueryComponent(examTypeId)}';
      final response = await ApiClient.get('exam/upcoming?subject=Model Test$typeQuery');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final examModel = UpcommingExamListModel.fromJson(responseData);

        if (examModel.data != null && examModel.data!.examList != null) {
          upcomingExams.assignAll(
            sortUpcomingExamsAscending(examModel.data!.examList!),
          );
        }
      } else {
        print("Failed to load upcoming exams: ${response.statusCode}");
      }
    } catch (e) {
      print("Fetch exam error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchLiveExams({String? examTypeId}) async {
    try {
      isLiveLoading.value = true;

      final typeQuery = examTypeId == null ? '' : '&exam_type_id=${Uri.encodeQueryComponent(examTypeId)}';
      final response = await ApiClient.get('exam/user?page=1&limit=20&isLive=true&subject=Model Test$typeQuery');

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

