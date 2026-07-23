import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/const/size_const/dynamic_size.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../../auth/widgets/s_text_field.dart';
import '../../exam/controllers/exams_controller.dart';
import '../coltrollers/leaderboard_controller.dart';

class LeaderBoardScreen extends StatelessWidget {
  const LeaderBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LeaderBoardController());
    final examsController = Get.find<ExamsController>();
    final searchController = TextEditingController();

    return Scaffold(
      backgroundColor: SColor.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: SAppBar(title: 'Leader Board'),
      ),
      body: Padding(
        padding: EdgeInsets.all(DynamicSize.medium()),
        child: Column(
          children: [
            /// 🔍 Search Field
            STextField(
              labelText: 'Search Exam',
              hintText: 'Enter exam name',
              controller: searchController,
              onChanged: (val) => examsController.searchExams(val),
            ),
            const SizedBox(height: 16),
            
            /// 🔽 Dropdown
            Obx(() {
              return DropdownButtonFormField<int>(
                value: examsController.examList.any(
                        (e) => e.examNumber ==
                        controller.selectedExamNumber.value)
                    ? controller.selectedExamNumber.value
                    : null,
                hint: const Text("Select Exam"),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: SColor.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: examsController.examList.map((exam) {
                  return DropdownMenuItem(
                    value: exam.examNumber,
                    child: Text(exam.examName),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    controller.updateSelectedExam(val);
                  }
                },
              );
            }),

            const SizedBox(height: 16),

            /// 🔥 CONTENT
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.leaderboardList.isEmpty &&
                    controller.currentUser == null) {
                  return const Center(child: Text("No Data"));
                }

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// 🔥 YOUR POSITION
                      if (controller.currentUser != null) ...[
                        Text("Your Position",
                            style: STextTheme.headLine()),
                        const SizedBox(height: 10),

                        _userTile(controller.currentUser!,
                            isCurrent: true),

                        const SizedBox(height: 20),
                      ],

                      /// 🔥 ALL POSITION
                      Text("All Position",
                          style: STextTheme.headLine()),
                      const SizedBox(height: 10),

                      ...controller.leaderboardList.map((user) {
                        final isCurrent =
                            controller.currentUser != null &&
                                user['student_phone'] ==
                                    controller.currentUser![
                                    'student_phone'];

                        return _userTile(user,
                            isCurrent: isCurrent);
                      }).toList(),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// 🧩 TILE DESIGN
  Widget _userTile(Map<String, dynamic> user,
      {bool isCurrent = false}) {
    final rank = user['rank'] ?? 0;

    Color bgColor = Colors.white;
    Color borderColor = SColor.borderColor;

    if (rank == 1) {
      bgColor = Colors.blue.withOpacity(0.1);
    } else if (rank == 2) {
      bgColor = Colors.green.withOpacity(0.1);
    } else if (rank == 3) {
      bgColor = Colors.orange.withOpacity(0.1);
    }

    if (isCurrent) {
      bgColor = Colors.purple.withOpacity(0.1);
      borderColor = Colors.purple;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          /// Rank
          Text(
            rank.toString().padLeft(2, '0'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 12),

          /// Avatar
          CircleAvatar(
            radius: 18,
            backgroundColor: SColor.primary,
            child: Text(
              user['student_name']?[0] ?? '',
              style: const TextStyle(color: Colors.white),
            ),
          ),

          const SizedBox(width: 12),

          /// Name + Score
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['student_name'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text("Score: ${user['score']}"),
              ],
            ),
          ),

          /// Icon
          if (isCurrent)
            const Icon(Icons.person, color: Colors.purple)
          else if (rank <= 3)
            const Icon(Icons.emoji_events, color: Colors.orange),
        ],
      ),
    );
  }
}