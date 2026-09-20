import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utils/exam_number_format.dart';
import '../../exam/controllers/exams_controller.dart';
import '../coltrollers/leaderboard_controller.dart';

class LeaderboardExamPicker extends StatelessWidget {
  const LeaderboardExamPicker({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  void _openSheet(BuildContext context) {
    final examsController = Get.find<ExamsController>();
    final leaderboardController = Get.find<LeaderBoardController>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.72;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Container(
            constraints: BoxConstraints(maxHeight: maxHeight),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 10.h),
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: SColor.borderColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Select exam',
                          style: STextTheme.headLine().copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close_rounded),
                        color: SColor.textSecondary,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search by exam name',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: SColor.surface,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: SColor.borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: SColor.borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(
                          color: SColor.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Flexible(
                  child: Obx(() {
                    final exams = examsController.examList;
                    final selected = leaderboardController.selectedExamNumber.value;

                    if (exams.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.all(32.r),
                        child: Text(
                          'No exams match your search',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: SColor.textSecondary,
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 24.h),
                      itemCount: exams.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: SColor.borderColor.withOpacity(0.5),
                      ),
                      itemBuilder: (context, index) {
                        final exam = exams[index];
                        final isSelected = exam.examNumber == selected;

                        return ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 4.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          tileColor: isSelected
                              ? SColor.primary.withOpacity(0.08)
                              : null,
                          title: Text(
                            exam.examName,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: SColor.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            'Exam ${ExamNumberFormat.withHash(exam.examNumber)}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: SColor.textSecondary,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: SColor.primary,
                                  size: 22.r,
                                )
                              : null,
                          onTap: () {
                            leaderboardController.updateSelectedExam(
                              exam.examNumber,
                            );
                            Navigator.pop(sheetContext);
                          },
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _selectedExamName(ExamsController exams, int selectedNumber) {
    if (selectedNumber == 0) return null;
    for (final exam in exams.examList) {
      if (exam.examNumber == selectedNumber) return exam.examName;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final examsController = Get.find<ExamsController>();
    final leaderboardController = Get.find<LeaderBoardController>();

    return Obx(() {
      final selectedNumber = leaderboardController.selectedExamNumber.value;
      final selectedName = _selectedExamName(examsController, selectedNumber);
      final displayText = selectedName ?? 'Select exam';

      return Material(
        color: SColor.surface,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: () => _openSheet(context),
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: SColor.borderColor),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 22.r,
                  color: SColor.primary,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selected exam',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: SColor.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        displayText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: selectedName != null
                              ? SColor.textPrimary
                              : SColor.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: SColor.textSecondary,
                  size: 26.r,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
