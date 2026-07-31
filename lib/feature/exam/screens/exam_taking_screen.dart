import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/theme/SColor.dart';

import '../controllers/exam_controller.dart';

class ExamTakingScreen extends StatefulWidget {
  const ExamTakingScreen({super.key});

  @override
  State<ExamTakingScreen> createState() =>
      _ExamTakingScreenState();
}

class _ExamTakingScreenState
    extends State<ExamTakingScreen> {

  final ExamController controller =
  Get.put(ExamController());

  @override
  void dispose() {
    // REMOVE Get.delete<ExamController>();
    // The controller is intentionally kept alive for the next exam.
    // The timer is already being safely cancelled in the Controller's onClose & startTimer methods.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: CircularProgressIndicator(
              color: SColor.primary,
              strokeWidth: 2.w,
            ),
          ),
        );
      }

      if (controller.exam == null) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Text("Exam not found or failed to load.", style: TextStyle(color: Colors.red)),
          ),
        );
      }

      final exam = controller.exam!;
      final question = exam.questions[controller.currentQuestionIndex.value];
      final totalQuestions = exam.questions.length;
      final currentIndex = controller.currentQuestionIndex.value;

      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: SColor.primary,
          elevation: 0,
          title: Text(
            exam.examName,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 16.r),
            onPressed: () => Get.back(),
            color: Colors.white,
          ),
          actions: [
            Container(
              margin: EdgeInsets.only(right: 16.w),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined, size: 16.r, color: Colors.white),
                  SizedBox(width: 6.w),
                  Text(
                    _formatTime(controller.remainingSeconds.value),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Progress Bar
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: SColor.primary.withOpacity(0.05),
                border: Border(
                  bottom: BorderSide(color: SColor.borderColor.withOpacity(0.5)),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Question ${currentIndex + 1}/$totalQuestions',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: SColor.textSecondary,
                        ),
                      ),
                      Text(
                        '${((currentIndex + 1) / totalQuestions * 100).round()}%',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: SColor.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  LinearProgressIndicator(
                    value: (currentIndex + 1) / totalQuestions,
                    backgroundColor: SColor.borderColor,
                    color: SColor.primary,
                    minHeight: 4.h,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ],
              ),
            ),

            // Question Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(20.r),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question Header
                      Container(
                        padding: EdgeInsets.all(16.r),
                        decoration: BoxDecoration(
                          color: SColor.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: SColor.primary.withOpacity(0.1)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 30.r,
                              height: 30.r,
                              decoration: BoxDecoration(
                                color: SColor.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${currentIndex + 1}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                'Question ${currentIndex + 1}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: SColor.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24.h),

                      // Question Text
                      Text(
                        question.title,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                          color: SColor.textPrimary,
                        ),
                      ),

                      SizedBox(height: 10.h),

                      // MCQ Options
                      if (question.answerType == 'mcq')
                        ...question.options.asMap().entries.map((entry) {
                          final index = entry.key;
                          final option = entry.value;
                          final isSelected = controller.answers[controller.currentQuestionIndex.value] == option;

                          return Padding(
                            padding: EdgeInsets.only(bottom: 10.h),
                            child: InkWell(
                              onTap: () => controller.selectMcq(controller.currentQuestionIndex.value, option),
                              borderRadius: BorderRadius.circular(12.r),
                              child: Container(
                                padding: EdgeInsets.all(14.r),
                                decoration: BoxDecoration(
                                  color: isSelected ? SColor.primary.withOpacity(0.1) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: isSelected ? SColor.primary : SColor.borderColor,
                                    width: isSelected ? 2.w : 1.w,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20.r,
                                      height: 20.r,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected ? SColor.primary : SColor.textSecondary.withOpacity(0.5),
                                          width: 2.w,
                                        ),
                                        color: isSelected ? SColor.primary : Colors.transparent,
                                      ),
                                      child: isSelected
                                          ? Icon(
                                        Icons.check_rounded,
                                        size: 14.r,
                                        color: Colors.white,
                                      )
                                          : null,
                                    ),
                                    SizedBox(width: 16.w),
                                    Expanded(
                                      child: Text(
                                        option,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                                          color: isSelected ? SColor.primary : SColor.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                      // Written Answer
                      if (question.answerType == 'written')
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: SColor.borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.all(16.r),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.edit_note_rounded,
                                          size: 16.r,
                                          color: SColor.textSecondary,
                                        ),
                                        SizedBox(width: 8.w),
                                        Text(
                                          'Your Answer',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                            color: SColor.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12.h),
                                    TextField(
                                      onChanged: (v) => controller.writeAnswer(
                                          controller.currentQuestionIndex.value, v),
                                      maxLines: 6,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: SColor.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: "Type your answer here...",
                                        hintStyle: TextStyle(color: SColor.textSecondary),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                height: 4.h,
                                decoration: BoxDecoration(
                                  color: SColor.primary,
                                  borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(12.r),
                                    bottomRight: Radius.circular(12.r),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Navigation Buttons
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: SColor.borderColor.withOpacity(0.5)),
                ),
              ),
              child: Row(
                children: [
                  // Previous Button
                  if (currentIndex > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => controller.currentQuestionIndex.value--,
                        icon: Icon(Icons.arrow_back_ios_rounded, size: 16.r),
                        label: Text('Previous'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SColor.textSecondary,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          side: BorderSide(color: SColor.borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                    ),

                  if (currentIndex > 0) SizedBox(width: 12.w),

                  // Next/Submit Button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (currentIndex < totalQuestions - 1) {
                          controller.currentQuestionIndex.value++;
                        } else {
                          controller.submitExam();
                        }
                      },
                      icon: Icon(
                        currentIndex < totalQuestions - 1
                            ? Icons.arrow_forward_ios_rounded
                            : Icons.check_circle_rounded,
                        size: 16.r,
                      ),
                      label: Text(
                        currentIndex < totalQuestions - 1
                            ? 'Next Question'
                            : 'Submit Exam',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SColor.primary,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  String _formatTime(int s) =>
      "${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}";
}