import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:mcqanalysis/core/local_storage/user_status.dart';
import 'package:mcqanalysis/feature/exam/controllers/exams_controller.dart';

class LeaderBoardController extends GetxController {
  final ExamsController _examsController = Get.put(ExamsController());
  
  RxInt selectedExamNumber = 0.obs;
  RxBool isLoading = false.obs;

  RxList<Map<String, dynamic>> leaderboardList =
      <Map<String, dynamic>>[].obs;

  Map<String, dynamic>? currentUser;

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

  /// 🔥 Modified List → current user always top
  List<Map<String, dynamic>> get modifiedList {
    if (currentUser == null) return leaderboardList;

    final current = Map<String, dynamic>.from(currentUser!);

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
    try {
      String? token = UserStatus.getAccessToken();

      final response = await http.get(
        Uri.parse(
          'https://mcq-analysis.vercel.app/api/v1/results/${selectedExamNumber.value}/leaderboard?page=$page&limit=$limit',
        ),
        headers: {
          'Authorization': '$token',
          'Content-Type': 'application/json',
        },
      );

      print('Leaderboard Response: ${response.statusCode} and  ${response.body}');

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);

        if (decodedData['success'] == true) {
          leaderboardList.value = List<Map<String, dynamic>>.from(
              decodedData['data']['data']);

          currentUser = decodedData['data']['current_user'] != null
              ? Map<String, dynamic>.from(
              decodedData['data']['current_user'])
              : null;
        } else {
          leaderboardList.clear();
          currentUser = null;
        }
      } else {
        leaderboardList.clear();
        currentUser = null;
      }
    } catch (e) {
      leaderboardList.clear();
      currentUser = null;
    } finally {
      isLoading.value = false;
    }
  }
}