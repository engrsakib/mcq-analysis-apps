import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/theme/SColor.dart';
import '../models/exam_model.dart';
import '../utils/exam_score_calculator.dart';
import '../widgets/math_formula_widget.dart';

class ExamResultScreen extends StatelessWidget {
  const ExamResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Arguments from ExamController.submitExam()
    final Map<String, dynamic> args = Get.arguments as Map<String, dynamic>;

    final ExamModel exam = args['exam'] as ExamModel;
    final Map<int, dynamic> answers = args['answers'] as Map<int, dynamic>;
    final int correctAnswers = args['correctAnswers'] as int;
    final int wrongAnswers = args['wrongAnswers'] as int;
    final int unanswered = args['unanswered'] as int;
    final double score = (args['score'] as num).toDouble();
    final int totalScore = args['total_score'] as int;
    final double rawMarks =
        (args['raw_marks'] as num?)?.toDouble() ?? score;
    final double negativeMarkPerWrong =
        (args['negative_mark_per_wrong'] as num?)?.toDouble() ?? 0;
    final double totalDeduction =
        (args['total_deduction'] as num?)?.toDouble() ?? 0;
    final bool isOnTime = args['is_on_time'] as bool;

    final double percentage =
    totalScore > 0 ? (score / totalScore * 100) : 0.0;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: SColor.primary,
        elevation: 0,
        title: Text(
          'Exam Result',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment://crossAxisAlignment
          CrossAxisAlignment.start,
          children: [
            // ── Score Card ──────────────────────────────────────────────
            _ScoreCard(
              examName: exam.examName,
              score: score,
              totalScore: totalScore,
              percentage: percentage,
              correctAnswers: correctAnswers,
              wrongAnswers: wrongAnswers,
              unanswered: unanswered,
              isOnTime: isOnTime,
              rawMarks: rawMarks,
              negativeMarkPerWrong: negativeMarkPerWrong,
              totalDeduction: totalDeduction,
            ),

            SizedBox(height: 20.h),

            // ── Question Review ──────────────────────────────────────────
            Text(
              'Question Review',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: SColor.textPrimary,
              ),
            ),

            SizedBox(height: 12.h),

            ...exam.questions.asMap().entries.map((entry) {
              final i = entry.key;
              final q = entry.value;
              final userAnswer = answers[i];

              if (q.answerType == 'mcq') {
                return _McqReviewCard(
                  index: i,
                  question: q,
                  userAnswer: userAnswer?.toString(),
                );
              } else {
                return _WrittenReviewCard(
                  index: i,
                  question: q,
                  userAnswer: userAnswer?.toString(),
                );
              }
            }),
          ],
        ),
      ),
    );
  }
}

// ── Score Summary Card ───────────────────────────────────────────────────────
class _ScoreCard extends StatelessWidget {
  final String examName;
  final double score;
  final int totalScore;
  final double percentage;
  final int correctAnswers;
  final int wrongAnswers;
  final int unanswered;
  final bool isOnTime;
  final double rawMarks;
  final double negativeMarkPerWrong;
  final double totalDeduction;

  const _ScoreCard({
    required this.examName,
    required this.score,
    required this.totalScore,
    required this.percentage,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.unanswered,
    required this.isOnTime,
    required this.rawMarks,
    required this.negativeMarkPerWrong,
    required this.totalDeduction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [SColor.primary, SColor.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: SColor.primary.withOpacity(0.3),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            examName,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),

          // Big score circle
          Container(
            width: 110.r,
            height: 110.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.15),
              border: Border.all(color: Colors.white30, width: 2.w),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${ExamScoreCalculator.formatScore(score)} / $totalScore',
                    style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 20.h),

          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _statItem(Icons.check_circle_rounded, '$correctAnswers', 'Correct',
                  Colors.greenAccent),
              _statItem(
                  Icons.cancel_rounded, '$wrongAnswers', 'Wrong', Colors.redAccent),
              _statItem(Icons.remove_circle_rounded, '$unanswered', 'Skipped',
                  Colors.orangeAccent),
              _statItem(
                isOnTime ? Icons.access_time_filled : Icons.timer_off,
                isOnTime ? 'Yes' : 'No',
                'On Time',
                isOnTime ? Colors.greenAccent : Colors.redAccent,
              ),
            ],
          ),

          if (negativeMarkPerWrong > 0) ...[
            SizedBox(height: 16.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Negative Marking',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _negativeRow('Raw marks', rawMarks),
                  _negativeRow('Wrong answers', wrongAnswers.toDouble(),
                      isCount: true),
                  _negativeRow('Deduction per wrong', negativeMarkPerWrong),
                  _negativeRow('Total deducted', totalDeduction,
                      isDeduction: true),
                  Divider(color: Colors.white24, height: 16.h),
                  _negativeRow('Final score', score, isFinal: true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _negativeRow(
    String label,
    double value, {
    bool isCount = false,
    bool isDeduction = false,
    bool isFinal = false,
  }) {
    final display = isCount
        ? value.toStringAsFixed(0)
        : ExamScoreCalculator.formatScore(value);
    final valueColor = isDeduction
        ? Colors.redAccent
        : isFinal
            ? Colors.greenAccent
            : Colors.white70;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isFinal ? Colors.white : Colors.white60,
              fontSize: 12.sp,
              fontWeight: isFinal ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            display,
            style: TextStyle(
              color: valueColor,
              fontSize: 12.sp,
              fontWeight: isFinal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(
      IconData icon, String value, String label, Color iconColor) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 22.r),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white60, fontSize: 11.sp),
        ),
      ],
    );
  }
}

// ── MCQ Review Card ──────────────────────────────────────────────────────────
class _McqReviewCard extends StatelessWidget {
  final int index;
  final dynamic question; // QuestionModel
  final String? userAnswer;

  const _McqReviewCard({
    required this.index,
    required this.question,
    this.userAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final bool isUnanswered = userAnswer == null;
    final bool isCorrect = !isUnanswered && userAnswer == question.correctAnswer;

    final Color statusColor = isUnanswered
        ? Colors.orange
        : isCorrect
        ? Colors.green
        : Colors.red;

    final IconData statusIcon = isUnanswered
        ? Icons.remove_circle_outline
        : isCorrect
        ? Icons.check_circle_rounded
        : Icons.cancel_rounded;

    final String statusLabel =
    isUnanswered ? 'Unanswered' : isCorrect ? 'Correct' : 'Wrong';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 1.5.w),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28.r,
                height: 28.r,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: MathFormulaWidget(
                  content: question.title,
                  layout: MathContentLayout.auto,
                  textStyle: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: SColor.textPrimary,
                    height: 1.4,
                  ),
                  formulaPadding: EdgeInsets.zero,
                ),
              ),
              SizedBox(width: 8.w),
              // Status badge
              Container(
                padding:
                EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 13.r, color: statusColor),
                    SizedBox(width: 4.w),
                    Text(
                      statusLabel,
                      style: TextStyle(
                          fontSize: 11.sp,
                          color: statusColor,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),
          Divider(height: 1.h),
          SizedBox(height: 12.h),

          // MCQ Options
          ...question.options.map<Widget>((opt) {
            final bool isCorrectOpt = opt == question.correctAnswer;
            final bool isUserOpt = opt == userAnswer;

            Color? bgColor;
            Color borderColor = Colors.grey.shade200;
            Color textColor = SColor.textPrimary;
            Widget? trailingIcon;

            if (isCorrectOpt) {
              bgColor = Colors.green.withOpacity(0.08);
              borderColor = Colors.green.withOpacity(0.4);
              textColor = Colors.green.shade700;
              trailingIcon = Icon(Icons.check_rounded,
                  size: 16.r, color: Colors.green);
            } else if (isUserOpt && !isCorrect) {
              bgColor = Colors.red.withOpacity(0.08);
              borderColor = Colors.red.withOpacity(0.4);
              textColor = Colors.red.shade700;
              trailingIcon =
              Icon(Icons.close_rounded, size: 16.r, color: Colors.red);
            }

            return Container(
              margin: EdgeInsets.only(bottom: 8.h),
              padding:
              EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: bgColor ?? Colors.transparent,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: MathFormulaWidget(
                      content: opt,
                      layout: MathContentLayout.auto,
                      textStyle: TextStyle(
                        fontSize: 13.sp,
                        color: textColor,
                        fontWeight: isCorrectOpt || isUserOpt
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                      formulaPadding: EdgeInsets.zero,
                    ),
                  ),
                  if (trailingIcon != null) trailingIcon,
                ],
              ),
            );
          }),

          // Marks info
          SizedBox(height: 4.h),
          Text(
            'Marks: ${question.marks}',
            style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

// ── Written Review Card ──────────────────────────────────────────────────────
class _WrittenReviewCard extends StatelessWidget {
  final int index;
  final dynamic question;
  final String? userAnswer;

  const _WrittenReviewCard({
    required this.index,
    required this.question,
    this.userAnswer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.blueGrey.withOpacity(0.2), width: 1.5.w),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28.r,
                height: 28.r,
                decoration: BoxDecoration(
                  color: Colors.blueGrey.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: MathFormulaWidget(
                  content: question.title,
                  layout: MathContentLayout.auto,
                  textStyle: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: SColor.textPrimary,
                    height: 1.4,
                  ),
                  formulaPadding: EdgeInsets.zero,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.blueGrey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_note_rounded,
                        size: 13.r, color: Colors.blueGrey),
                    SizedBox(width: 4.w),
                    Text(
                      'Written',
                      style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.blueGrey,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),
          Divider(height: 1.h),
          SizedBox(height: 12.h),

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Answer:',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: SColor.textSecondary,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  userAnswer?.isNotEmpty == true
                      ? userAnswer!
                      : '(No answer provided)',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: userAnswer?.isNotEmpty == true
                        ? SColor.textPrimary
                        : Colors.grey[400],
                    fontStyle: userAnswer?.isNotEmpty == true
                        ? FontStyle.normal
                        : FontStyle.italic,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 8.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.06),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, size: 13.r, color: Colors.blue),
                SizedBox(width: 4.w),
                Text(
                  'Written answers are reviewed \nmanually by the examiner',
                  style: TextStyle(fontSize: 10.sp, color: Colors.blue),
                ),
              ],
            ),
          ),

          SizedBox(height: 4.h),
          Text(
            'Marks: ${question.marks}',
            style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}