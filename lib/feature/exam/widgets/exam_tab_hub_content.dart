import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/exam_controller.dart';
import '../controllers/exams_controller.dart';
import '../controllers/subjective_exams_controller.dart';
import '../models/exam_list_model.dart';
import '../models/upcomming_exam_list_model.dart';
import '../screens/exam_screen.dart';
import '../screens/exam_taking_screen.dart';
import '../screens/subjective_exam_screen.dart';
import '../utils/exam_navigation_helper.dart';
import '../utils/exam_sort_utils.dart';
import '../../home/widgets/live_exam_section.dart';

class ExamTabHubContent extends StatelessWidget {
  const ExamTabHubContent({super.key});

  @override
  Widget build(BuildContext context) {
    final examController = Get.find<ExamController>();
    final examsController = Get.find<ExamsController>();
    final subjectiveController = Get.find<SubjectiveExamsController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LiveExamSection(
          showSeeAll: true,
          onSeeAll: () => Get.to(
            () => const ExamScreen(liveExamsOnly: true),
          ),
        ),
        SizedBox(height: 24.h),
        _UpcomingExamsSection(examController: examController),
        SizedBox(height: 24.h),
        _PreviousExamsSection(examsController: examsController),
        SizedBox(height: 24.h),
        LiveExamSection(
          variant: LiveExamSectionVariant.subjective,
          showSeeAll: true,
        ),
        SizedBox(height: 24.h),
        _SubjectiveModelTestSection(
          subjectiveController: subjectiveController,
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}

class _UpcomingExamsSection extends StatelessWidget {
  const _UpcomingExamsSection({required this.examController});

  final ExamController examController;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (examController.isLoading.value) {
        return SizedBox(
          height: 160.h,
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      if (examController.upcomingExams.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeaderRow(
            title: 'Upcoming Exams',
            icon: Icons.event_available,
            onSeeAll: () => Get.to(
              () => const ExamScreen(upcomingExamsOnly: true),
            ),
          ),
          SizedBox(
            height: 160.h,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              itemCount: examController.upcomingExams.length,
              itemBuilder: (_, index) {
                final exam = examController.upcomingExams[index];
                return _UpcomingExamCard(exam: exam);
              },
            ),
          ),
        ],
      );
    });
  }
}

class _UpcomingExamCard extends StatelessWidget {
  const _UpcomingExamCard({required this.exam});

  final UpcomingExamData exam;

  @override
  Widget build(BuildContext context) {
    final isStarted = exam.isStarted ?? false;
    final isCompleted = exam.isCompleted ?? false;
    final statusColor =
        isStarted ? Colors.green : (isCompleted ? Colors.grey : SColor.primary);
    final statusText =
        isStarted ? 'Live Now' : (isCompleted ? 'Ended' : 'Upcoming');
    final formattedTime = DateFormat('dd MMMM, hh:mm a').format(
      DateTime.parse(exam.examDateTime.toString()).toLocal(),
    );

    return Container(
      width: 330.w,
      margin: EdgeInsets.only(right: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1.r,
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
                backgroundColor: statusColor.withOpacity(0.05),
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
                      _statusBadge(statusText, statusColor),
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
                    exam.examName ?? 'N/A',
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
                      _examInfoTile(
                        Icons.timer_rounded,
                        '${exam.durationMinutes} Min',
                      ),
                      SizedBox(width: 16.w),
                      _examInfoTile(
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
                      onPressed: isStarted
                          ? () => Get.to(
                                () => ExamTakingScreen(),
                                arguments: {'examNumber': exam.examNumber},
                              )
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isStarted ? SColor.primary : Colors.grey.shade200,
                        foregroundColor:
                            isStarted ? Colors.white : Colors.grey.shade500,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        isStarted
                            ? 'Enter Exam Hall'
                            : 'Starts at $formattedTime',
                        style: isStarted
                            ? TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              )
                            : TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey.shade600,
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
}

class _PreviousExamsSection extends StatelessWidget {
  const _PreviousExamsSection({required this.examsController});

  final ExamsController examsController;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final exams = sortExamsDescending(
        examsController.examList.where((exam) => exam.isPreviousExam).toList(),
      );

      if (exams.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeaderRow(
            title: 'Previous Exams',
            icon: Icons.quiz,
            onSeeAll: () => Get.to(
              () => const ExamScreen(previousExamsOnly: true),
            ),
          ),
          ExamPreviewCarousel(exams: exams),
        ],
      );
    });
  }
}

class _SubjectiveModelTestSection extends StatelessWidget {
  const _SubjectiveModelTestSection({required this.subjectiveController});

  final SubjectiveExamsController subjectiveController;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final exams = subjectiveController.homePreviewExams;
      final isLoading = subjectiveController.isLoading.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeaderRow(
            title: 'Subjective Model Test',
            icon: Icons.menu_book_outlined,
            onSeeAll: () => Get.to(() => const SubjectiveExamScreen()),
          ),
          if (isLoading)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: const Center(child: CircularProgressIndicator()),
            )
          else if (exams.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Text(
                'No subjective model tests yet. Open Subjective Model Test from the menu to browse subjects.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13.sp,
                ),
              ),
            )
          else
            ExamPreviewCarousel(exams: exams, showSubjectLabel: true),
        ],
      );
    });
  }
}

class ExamPreviewCarousel extends StatelessWidget {
  const ExamPreviewCarousel({
    super.key,
    required this.exams,
    this.showSubjectLabel = false,
  });

  final List<ExamListModel> exams;
  final bool showSubjectLabel;

  @override
  Widget build(BuildContext context) {
    return CarouselSlider.builder(
      options: CarouselOptions(
        height: 180.h,
        autoPlay: true,
        viewportFraction: 0.85,
        enlargeCenterPage: true,
        enableInfiniteScroll: exams.length > 1,
      ),
      itemCount: exams.length,
      itemBuilder: (_, index, __) {
        final exam = exams[index];
        final formattedDate = DateTimeUtils.formatDate(exam.examDateTime);
        final formattedTime = DateTimeUtils.formatTime(exam.examDateTime);
        final isLive = exam.isCurrentlyLive;
        final isDone = exam.isCompleted || exam.isSubmitted;
        final canAttend = exam.isActionEnabled;
        final isPracticeAvailable = exam.isPracticeMode && exam.isCompleted;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 45.r,
                    height: 45.r,
                    decoration: BoxDecoration(
                      color: SColor.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: Text(
                        exam.examName.isNotEmpty
                            ? exam.examName[0].toUpperCase()
                            : 'E',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: SColor.primary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.examName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: STextTheme.subHeadLine().copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (showSubjectLabel) ...[
                          SizedBox(height: 2.h),
                          Text(
                            exam.subject,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.purple.shade700,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        Text(
                          'Exam ID: #${exam.examNumber}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isLive)
                    _miniBadge('LIVE', Colors.red)
                  else if (isPracticeAvailable)
                    _miniBadge('PRACTICE', Colors.purple)
                  else if (isDone)
                    _miniBadge('COMPLETED', Colors.green),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 14.r, color: Colors.blue),
                  SizedBox(width: 6.w),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Icon(Icons.access_time, size: 14.r, color: Colors.orange),
                  SizedBox(width: 6.w),
                  Text(
                    formattedTime,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 38.h,
                child: ElevatedButton(
                  onPressed: canAttend
                      ? () => ExamNavigationHelper.openExam(
                            exam.examNumber,
                            listItem: exam,
                          )
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        canAttend ? SColor.primary : Colors.grey.shade200,
                    foregroundColor:
                        canAttend ? Colors.white : Colors.grey.shade500,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    isPracticeAvailable
                        ? 'Practice Again'
                        : isDone
                            ? 'Already Attended'
                            : isLive
                                ? 'Start Exam'
                                : 'Starts at $formattedTime',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget _sectionHeaderRow({
  required String title,
  required IconData icon,
  required VoidCallback onSeeAll,
}) {
  return Row(
    children: [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            Icon(icon, color: SColor.primary, size: 16.r),
            SizedBox(width: 8.w),
            Text(
              title,
              style: STextTheme.subHeadLine().copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      const Spacer(),
      TextButton(onPressed: onSeeAll, child: const Text('See All')),
    ],
  );
}

Widget _statusBadge(String text, Color color) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8.r),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 10.sp,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

Widget _miniBadge(String text, Color color) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8.r),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 10.sp,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

Widget _examInfoTile(IconData icon, String label) {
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
