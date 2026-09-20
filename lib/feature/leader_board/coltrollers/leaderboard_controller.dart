import 'dart:convert';
import 'dart:developer' as developer;

import 'package:get/get.dart';
import 'package:mcqanalysis/core/local_storage/user_status.dart';
import 'package:mcqanalysis/core/network/api_client.dart';
import 'package:mcqanalysis/feature/exam/controllers/exams_controller.dart';

class LeaderBoardController extends GetxController {
  final ExamsController _examsController = Get.put(ExamsController());

  RxInt selectedExamNumber = 0.obs;
  RxBool isLoading = false.obs;
  RxnString loadMessage = RxnString();

  RxList<Map<String, dynamic>> leaderboardList =
      <Map<String, dynamic>>[].obs;

  final Rxn<Map<String, dynamic>> currentUser = Rxn<Map<String, dynamic>>();

  /// True after a successful leaderboard API response for the selected exam.
  final RxBool fetchSucceeded = false.obs;

  /// Show "Your Position" hint when logged in, results are viewable, but user has no row.
  bool get showNoPersonalResultHint {
    if (isLoading.value || !fetchSucceeded.value) return false;
    if (selectedExamNumber.value == 0) return false;
    if (currentUser.value != null) return false;

    final msg = loadMessage.value?.trim();
    if (msg != null && msg.isNotEmpty) return false;

    return true;
  }

  @override
  void onInit() {
    super.onInit();
    _initializeLeaderboard();
  }

  Future<void> _initializeLeaderboard() async {
    await _examsController.getExamList();
    if (_examsController.examList.isNotEmpty) {
      selectedExamNumber.value = _examsController.examList.first.examNumber;
      fetchLeaderBoard();
    }
  }

  void updateSelectedExam(int examNumber) {
    selectedExamNumber.value = examNumber;
    fetchLeaderBoard();
  }

  /// Modified list → current user always top (legacy helper).
  List<Map<String, dynamic>> get modifiedList {
    if (currentUser.value == null) return leaderboardList;

    final current = Map<String, dynamic>.from(currentUser.value!);

    final exists = leaderboardList.any(
      (e) => e['student_phone'] == current['student_phone'],
    );

    if (!exists) {
      return [current, ...leaderboardList];
    }

    final list = List<Map<String, dynamic>>.from(leaderboardList);

    list.removeWhere(
      (e) => e['student_phone'] == current['student_phone'],
    );

    return [current, ...list];
  }

  Future<void> fetchLeaderBoard({int page = 1, int limit = 500}) async {
    if (selectedExamNumber.value == 0) return;

    isLoading.value = true;
    loadMessage.value = null;
    fetchSucceeded.value = false;

    try {
      final token = UserStatus.getAccessToken();
      if (token == null || token.trim().isEmpty) {
        loadMessage.value = 'Please log in to view the leaderboard.';
        leaderboardList.clear();
        currentUser.value = null;
        return;
      }

      final endpoint =
          'results/${selectedExamNumber.value}/leaderboard?page=$page&limit=$limit';

      final response = await ApiClient.get(endpoint);

      developer.log(
        'Leaderboard ${response.statusCode} exam=${selectedExamNumber.value}',
        name: 'LeaderBoardController',
      );

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body) as Map<String, dynamic>;

        if (decodedData['success'] == true) {
          final payload = decodedData['data'] as Map<String, dynamic>? ?? {};
          final rows = payload['data'];
          leaderboardList.value = rows is List
              ? List<Map<String, dynamic>>.from(
                  rows.map(
                    (e) => Map<String, dynamic>.from(e as Map),
                  ),
                )
              : <Map<String, dynamic>>[];

          final current = payload['current_user'];
          currentUser.value = current != null
              ? Map<String, dynamic>.from(current as Map)
              : null;

          fetchSucceeded.value = true;

          if (leaderboardList.isEmpty && currentUser.value == null) {
            loadMessage.value =
                'No rankings yet. Results may not be published for this exam.';
            fetchSucceeded.value = false;
          }
          return;
        }

        loadMessage.value =
            decodedData['message']?.toString() ?? 'Could not load leaderboard.';
        leaderboardList.clear();
        currentUser.value = null;
        return;
      }

      loadMessage.value =
          'Could not load leaderboard (HTTP ${response.statusCode}).';
      leaderboardList.clear();
      currentUser.value = null;
    } catch (e, st) {
      developer.log(
        'Leaderboard fetch failed',
        name: 'LeaderBoardController',
        error: e,
        stackTrace: st,
      );
      loadMessage.value = 'Network error while loading leaderboard.';
      leaderboardList.clear();
      currentUser.value = null;
    } finally {
      isLoading.value = false;
    }
  }
}
