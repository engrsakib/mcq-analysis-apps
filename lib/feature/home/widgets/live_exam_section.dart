import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utils/exam_time_utils.dart';
import '../../exam/controllers/exam_controller.dart';
import '../../exam/models/exam_list_model.dart';
import '../../exam/utils/exam_navigation_helper.dart';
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
    final controller = Get.find<ExamController>();

    return Obx(() {
      if (controller.isLiveLoading.value) {
        return SizedBox(
          height: 160.h,
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      if (controller.liveExams.isEmpty) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.sensors, color: SColor.primary, size: 16.r),
                  SizedBox(width: 8.w),
                  Text(
                    'Live Exams',
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (showSeeAll) ...[
                    const Spacer(),
                    TextButton(
                      onPressed: onSeeAll,
                      child: const Text('See All'),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 12.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Colors.grey.shade500,
                      size: 22.r,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'No Live Exam is currently available',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13.sp,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              children: [
                Icon(Icons.sensors, color: SColor.primary, size: 16.r),
                SizedBox(width: 8.w),
                Text(
                  'Live Exams',
                  style: STextTheme.subHeadLine().copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (showSeeAll) ...[
                  const Spacer(),
                  TextButton(
                    onPressed: onSeeAll,
                    child: const Text('See All'),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            height: 170.h,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              itemCount: controller.liveExams.length,
              itemBuilder: (_, index) {
                return LiveExamCard(exam: controller.liveExams[index]);
              },
            ),
          ),
        ],
      );
    });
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

    return Container(
      width: 330.w,
      margin: EdgeInsets.only(right: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.red.withOpacity(0.4),
          width: 1.5.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.15),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 6.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          children: [
            Positioned(
              right: -20.w,
              top: -20.h,
              child: CircleAvatar(
                radius: 50.r,
                backgroundColor: Colors.red.withOpacity(0.05),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(20.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const PulsingLiveBadge(),
                      Text(
                        '#${exam.examNumber}',
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 9.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    exam.examName,
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      _infoTile(Icons.timer_rounded, '$timeLeft'),
                      SizedBox(width: 16.w),
                      _infoTile(
                        Icons.analytics_rounded,
                        '${exam.totalMarks} Marks',
                      ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 35.h,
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
                        'Join Now',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 12.r, color: Colors.grey.shade600),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade700, fontSize: 12.sp),
        ),
      ],
    );
  }
}
