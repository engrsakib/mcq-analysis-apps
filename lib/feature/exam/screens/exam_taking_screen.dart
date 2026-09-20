import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/exam_controller.dart';
import '../models/question_model.dart';
import '../utils/mcq_answer_utils.dart';
import '../widgets/math_formula_widget.dart';

class ExamTakingScreen extends StatefulWidget {
  const ExamTakingScreen({super.key});

  @override
  State<ExamTakingScreen> createState() => _ExamTakingScreenState();
}

class _ExamTakingScreenState extends State<ExamTakingScreen>
    with WidgetsBindingObserver {
  final ExamController controller = Get.put(ExamController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    controller.onAppLifecycleState(state.name);
  }

  Future<void> _handleBackPress() async {
    if (controller.isCheated.value) {
      final shouldLeave = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            title: Text(
              'Leave exam?',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: SColor.textPrimary,
              ),
            ),
            content: Text(
              'This attempt is already marked as cheated. You can leave now or stay to change answers and submit.',
              style: TextStyle(
                fontSize: 14.sp,
                height: 1.4,
                color: SColor.textSecondary,
              ),
            ),
            actionsPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: Text(
                        'Stay',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SColor.error,
                        side: BorderSide(
                          color: SColor.error.withValues(alpha: 0.5),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: Text(
                        'Leave',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );

      if (shouldLeave == true && mounted) {
        controller.leaveExamWithoutCheat();
      }
      return;
    }

    final markCheated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Leave exam?',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: SColor.textPrimary,
            ),
          ),
          content: Text(
            'No — stay in the exam. Yes — record a proctoring violation (cheated); you stay on this screen and can still answer and submit.',
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.4,
              color: SColor.textSecondary,
            ),
          ),
          actionsPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
          actions: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'No',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SColor.error,
                      side: BorderSide(color: SColor.error.withValues(alpha: 0.5)),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'Yes',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (markCheated == true && mounted) {
      controller.markProctoringViolation('navigation');
    }
  }

  TextStyle _bodyTextStyle({FontWeight? fontWeight, Color? color}) {
    return TextStyle(
      fontSize: 16.sp,
      fontWeight: fontWeight ?? FontWeight.w500,
      height: 1.5,
      color: color ?? SColor.textPrimary,
    );
  }

  TextStyle _optionTextStyle({required bool isSelected}) {
    return TextStyle(
      fontSize: 12.sp,
      fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
      color: isSelected ? SColor.primary : SColor.textPrimary,
      height: 1.4,
    );
  }

  Widget _buildMathFormula(QuestionModel question) {
    final formula = question.mathFormula?.trim() ?? '';
    if (formula.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: SColor.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: SColor.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Formula',
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: SColor.textSecondary,
              ),
            ),
            SizedBox(height: 8.h),
            MathFormulaWidget(
              content: formula,
              layout: MathContentLayout.formulaBlock,
              textStyle: _bodyTextStyle(fontWeight: FontWeight.w600),
              formulaPadding: EdgeInsets.symmetric(vertical: 6.h),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMcqOptions(
    ExamController ctrl,
    QuestionModel question,
    int questionIndex,
  ) {
    if (question.options.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 8.h),
        child: Text(
          'No options available for this question.',
          style: TextStyle(fontSize: 12.sp, color: SColor.textSecondary),
        ),
      );
    }

    return Column(
      children: question.options.map((option) {
        final isSelected =
            mcqAnswersMatch(ctrl.answers[questionIndex], option);

        return Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: InkWell(
            onTap: () => ctrl.selectMcq(questionIndex, option),
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: isSelected
                    ? SColor.primary.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isSelected ? SColor.primary : SColor.borderColor,
                  width: isSelected ? 2.w : 1.w,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20.r,
                    height: 20.r,
                    margin: EdgeInsets.only(top: 2.h),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? SColor.primary
                            : SColor.textSecondary.withOpacity(0.5),
                        width: 2.w,
                      ),
                      color: isSelected ? SColor.primary : Colors.transparent,
                    ),
                    child: isSelected
                        ? Icon(Icons.check_rounded,
                            size: 14.r, color: Colors.white)
                        : null,
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final content = parseMcqOption(option);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (content.hasImage)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.network(
                                  content.imageUrl,
                                  height: 96.h,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Text(
                                    'Option image',
                                    style: _optionTextStyle(
                                        isSelected: isSelected),
                                  ),
                                ),
                              ),
                            if (content.hasImage && content.hasText)
                              SizedBox(height: 8.h),
                            if (content.hasText)
                              MathFormulaWidget(
                                content: content.text,
                                layout: MathContentLayout.singleLineFormula,
                                textStyle:
                                    _optionTextStyle(isSelected: isSelected),
                                formulaPadding: EdgeInsets.zero,
                              ),
                            if (!content.hasImage && !content.hasText)
                              MathFormulaWidget(
                                content: option,
                                layout: MathContentLayout.singleLineFormula,
                                textStyle:
                                    _optionTextStyle(isSelected: isSelected),
                                formulaPadding: EdgeInsets.zero,
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWrittenAnswer(ExamController ctrl, int questionIndex) {
    return Container(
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
                    Icon(Icons.edit_note_rounded,
                        size: 16.r, color: SColor.textSecondary),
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
                TextFormField(
                  key: ValueKey('written_$questionIndex'),
                  initialValue: ctrl.answers[questionIndex]?.toString() ?? '',
                  onChanged: (value) => ctrl.writeAnswer(questionIndex, value),
                  maxLines: 6,
                  style: TextStyle(fontSize: 12.sp, color: SColor.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Type your answer here...',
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
    );
  }

  Widget _buildQuestionCard(
    ExamController ctrl,
    QuestionModel question,
    int questionIndex,
    int totalQuestions,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: questionIndex < totalQuestions - 1 ? 16.h : 0),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: SColor.borderColor.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                  decoration: const BoxDecoration(
                    color: SColor.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${questionIndex + 1}',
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
                    'Question ${questionIndex + 1}',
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
          MathFormulaWidget(
            content: question.title,
            layout: MathContentLayout.auto,
            textStyle: _bodyTextStyle(),
            formulaPadding: EdgeInsets.zero,
          ),
          if (question.description.trim().isNotEmpty) ...[
            SizedBox(height: 10.h),
            MathFormulaWidget(
              content: question.description,
              layout: MathContentLayout.auto,
              textStyle: _bodyTextStyle(
                fontWeight: FontWeight.w400,
                color: SColor.textSecondary,
              ),
              formulaPadding: EdgeInsets.zero,
            ),
          ],
          if (question.imageUrl != null && question.imageUrl!.isNotEmpty) ...[
            SizedBox(height: 12.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Image.network(
                question.imageUrl!,
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ],
          SizedBox(height: 10.h),
          _buildMathFormula(question),
          if (question.answerType == 'mcq')
            _buildMcqOptions(ctrl, question, questionIndex),
          if (question.answerType == 'written')
            _buildWrittenAnswer(ctrl, questionIndex),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () {
            print('[ExamTakingScreen] Submit Exam button pressed');
            controller.submitExam();
          },
          icon: Icon(Icons.check_circle_rounded, size: 18.r),
          label: const Text('Submit Exam'),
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
    );
  }

  Widget _buildQuestionsFeed(ExamController ctrl, List<QuestionModel> questions) {
    return Scrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.all(20.r),
        itemCount: questions.length + 1,
        itemBuilder: (context, index) {
          if (index == questions.length) {
            return _buildSubmitButton();
          }

          return _buildQuestionCard(
            ctrl,
            questions[index],
            index,
            questions.length,
          );
        },
      ),
    );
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
            child: Text(
              'Exam not found or failed to load.',
              style: TextStyle(color: Colors.red, fontSize: 14.sp),
            ),
          ),
        );
      }

      final exam = controller.exam!;
      final questions = exam.questions;

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _handleBackPress();
        },
        child: Scaffold(
          backgroundColor: SColor.surface,
          appBar: AppBar(
            backgroundColor: SColor.primary,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Text(
              exam.examName,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
            actions: [
              Obx(() {
                if (controller.isPracticePhase.value) {
                  return Container(
                    margin: EdgeInsets.only(right: 16.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: Colors.white.withOpacity(0.35)),
                    ),
                    child: Text(
                      'Practice',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  );
                }

                return Container(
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
                        DateTimeUtils.formatCountdown(
                          controller.remainingSeconds.value,
                        ),
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
          body: Column(
            children: [
              if (controller.loadedFromOfflineCache.value)
                Container(
                  width: double.infinity,
                  color: Colors.orange.shade100,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: Text(
                    'Offline mode — using cached exam. Submit will queue until online.',
                    style: TextStyle(fontSize: 11.sp, color: Colors.orange.shade900),
                  ),
                ),
              Obx(() {
                if (controller.isPracticePhase.value) {
                  return Container(
                    width: double.infinity,
                    color: Colors.green.shade50,
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    child: Text(
                      'Practice mode — official exam time has ended. Submit when ready (not on time).',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: Colors.green.shade900,
                      ),
                    ),
                  );
                }
                if (!controller.isLateAttempt.value) {
                  return const SizedBox.shrink();
                }
                return Container(
                  width: double.infinity,
                  color: Colors.amber.shade100,
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: Text(
                    'Late attempt — submit before the official timer ends for on-time credit.',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.amber.shade900,
                    ),
                  ),
                );
              }),
              Obx(() {
                if (!controller.isCheated.value) {
                  return const SizedBox.shrink();
                }
                return Container(
                  width: double.infinity,
                  color: Colors.red.shade100,
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Text(
                    'Proctoring violation recorded — you can still answer and submit (marked cheated, not on-time).',
                    style:
                        TextStyle(fontSize: 11.sp, color: Colors.red.shade900),
                  ),
                );
              }),
              Expanded(
                child: GetBuilder<ExamController>(
                  builder: (ctrl) => _buildQuestionsFeed(ctrl, questions),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
