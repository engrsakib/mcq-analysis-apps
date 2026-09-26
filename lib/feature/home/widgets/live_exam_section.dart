import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utils/exam_time_utils.dart';
import '../../../core/utils/exam_number_format.dart';
import '../../exam/controllers/exam_controller.dart';
import '../../exam/controllers/subjective_exams_controller.dart';
import '../../exam/models/exam_list_model.dart';
import '../../exam/screens/exam_screen.dart';
import '../../exam/utils/exam_navigation_helper.dart';
import '../../exam/utils/exam_sort_utils.dart';
import 'home_section_widgets.dart';
import 'pulsing_live_badge.dart';

class LiveExamSection extends StatelessWidget {
  final bool showSeeAll;
  final VoidCallback? onSeeAll;

  const LiveExamSection({
    super.key,
    this.showSeeAll = false,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final examController = Get.find<ExamController>();
    final subjectiveController = Get.find<SubjectiveExamsController>();

    return Obx(() {
      final isLoading = examController.isLiveLoading.value ||
          subjectiveController.isLiveLoading.value;
      final exams = mergeLiveExamLists(
        examController.liveExams,
        subjectiveController.liveExams,
      );

      return _buildContent(
        isLoading: isLoading,
        exams: exams,
        onSeeAll: onSeeAll ??
            () => Get.to(() => const ExamScreen(liveExamsOnly: true)),
      );
    });
  }

  Widget _buildContent({
    required bool isLoading,
    required List<ExamListModel> exams,
    required VoidCallback onSeeAll,
  }) {
    if (isLoading) {
      return SizedBox(
        height: 160.h,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (exams.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeSectionHeader(
            title: 'Live Exams',
            onSeeAll: showSeeAll ? onSeeAll : null,
          ),
          const HomeEmptyHint(
            message: 'No live exam is currently available.',
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: 'Live Exams',
          onSeeAll: showSeeAll ? onSeeAll : null,
        ),
        SizedBox(
          height: 168.h,
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            scrollDirection: Axis.horizontal,
            itemCount: exams.length,
            itemBuilder: (_, index) {
              return LiveExamCard(exam: exams[index]);
            },
          ),
        ),
      ],
    );
  }
}

class LiveExamCard extends StatelessWidget {
  final ExamListModel exam;

  const LiveExamCard({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    final timeLeft = ExamTimeUtils.formatTimeRemaining(
      exam.examDateTime,
      exam.durationMinutes,
    );

    return HomeSurfaceCard(
      width: 300.w,
      margin: EdgeInsets.only(right: 12.w),
      padding: EdgeInsets.all(16.r),
      borderColor: const Color(0xFFFFCDD2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const PulsingLiveBadge(),
              Text(
                ExamNumberFormat.withHash(exam.examNumber),
                style: TextStyle(
                  color: SColor.textSecondary,
                  fontSize: 11.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            exam.examName,
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: SColor.textPrimary,
              height: 1.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (exam.isSubjectiveExam) ...[
            SizedBox(height: 4.h),
            Text(
              exam.subject,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.purple.shade700,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          SizedBox(height: 10.h),
          Row(
            children: [
              _infoTile(Icons.timer_outlined, timeLeft),
              SizedBox(width: 14.w),
              _infoTile(Icons.bar_chart_rounded, '${exam.totalMarks} marks'),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 40.h,
            child: ElevatedButton(
              onPressed: () => ExamNavigationHelper.openExam(
                exam.examNumber,
                listItem: exam,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: SColor.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Join now',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14.r, color: SColor.textSecondary),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            color: SColor.textSecondary,
            fontSize: 12.sp,
          ),
        ),
      ],
    );
  }
}
