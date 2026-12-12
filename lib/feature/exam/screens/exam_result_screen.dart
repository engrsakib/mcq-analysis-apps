import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/theme/SColor.dart';
import '../../settings/controllers/user_info_controller.dart';
import '../models/exam_model.dart';
import '../services/exam_result_pdf_service.dart';
import '../utils/exam_score_calculator.dart';
import '../utils/mcq_answer_utils.dart';
import '../widgets/math_formula_widget.dart';

class ExamResultScreen extends StatefulWidget {
  const ExamResultScreen({super.key});

  @override
  State<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends State<ExamResultScreen> {
  late final ExamModel exam;
  late final Map<int, dynamic> answers;
  late final int correctAnswers;
  late final int wrongAnswers;
  late final int unanswered;
  late final double score;
  late final int totalScore;
  late final double rawMarks;
  late final double negativeMarkPerWrong;
  late final double totalDeduction;
  late final bool isOnTime;
  late final bool isCheated;
  late final bool submittedOffline;
  String _selectedTopic = 'All topics';
  bool _isGeneratingPdf = false;

  bool get _pdfActionsEnabled => !_isGeneratingPdf;

  List<String> get _reviewTopics {
    final topics = exam.questions
        .map((question) => question.topicName)
        .whereType<String>()
        .where((topic) => topic.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['All topics', ...topics];
  }

  List<dynamic> get _filteredReviewQuestions {
    if (_selectedTopic == 'All topics') return exam.questions;
    return exam.questions
        .where((question) => question.topicName == _selectedTopic)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    final Map<String, dynamic> args = Get.arguments as Map<String, dynamic>;

    exam = args['exam'] as ExamModel;
    answers = args['answers'] as Map<int, dynamic>;
    correctAnswers = args['correctAnswers'] as int;
    wrongAnswers = args['wrongAnswers'] as int;
    unanswered = args['unanswered'] as int;
    score = (args['score'] as num).toDouble();
    totalScore = args['total_score'] as int;
    rawMarks = (args['raw_marks'] as num?)?.toDouble() ?? score;
    negativeMarkPerWrong =
        (args['negative_mark_per_wrong'] as num?)?.toDouble() ?? 0;
    totalDeduction = (args['total_deduction'] as num?)?.toDouble() ?? 0;
    isOnTime = args['is_on_time'] as bool? ?? true;
    isCheated = args['is_cheated'] as bool? ?? false;
    submittedOffline = args['submitted_offline'] as bool? ?? false;
  }

  ExamResultPdfData _buildPdfData() {
    String studentName = 'Student';
    String? studentPhone;

    if (Get.isRegistered<UserInfoController>()) {
      final userInfo = Get.find<UserInfoController>();
      if (userInfo.userInfoList.isNotEmpty) {
        studentName = userInfo.userInfoList.first.name;
        studentPhone = userInfo.userInfoList.first.phoneNumber;
      }
    }

    return ExamResultPdfData(
      exam: exam,
      answers: answers,
      studentName: studentName,
      studentPhone: studentPhone,
      correctAnswers: correctAnswers,
      wrongAnswers: wrongAnswers,
      unanswered: unanswered,
      score: score,
      totalScore: totalScore,
      isOnTime: isOnTime,
      rawMarks: rawMarks,
      negativeMarkPerWrong: negativeMarkPerWrong,
      totalDeduction: totalDeduction,
    );
  }

  Future<void> _showPdfOptions(BuildContext context) async {
    if (!_pdfActionsEnabled) return;

    if (Get.isRegistered<UserInfoController>()) {
      try {
        final userInfo = Get.find<UserInfoController>();
        if (userInfo.userInfoList.isEmpty) {
          await userInfo.fetchUserInfo();
        }
      } catch (_) {
        // PDF can still generate with default student name.
      }
    }

    if (!context.mounted) return;

    final pdfData = _buildPdfData();

    showModalBottomSheet<void>(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading:
                      Icon(Icons.picture_as_pdf_rounded, color: SColor.primary),
                  title: const Text('Save / Share PDF'),
                  subtitle: const Text('Download or share the result sheet'),
                  enabled: _pdfActionsEnabled,
                  onTap: _pdfActionsEnabled
                      ? () async {
                          Navigator.pop(sheetContext);
                          await _exportPdf(context, pdfData, share: true);
                        }
                      : null,
                ),
                ListTile(
                  leading: Icon(Icons.print_rounded, color: SColor.primary),
                  title: const Text('Print PDF'),
                  subtitle: const Text('Open print preview'),
                  enabled: _pdfActionsEnabled,
                  onTap: _pdfActionsEnabled
                      ? () async {
                          Navigator.pop(sheetContext);
                          await _exportPdf(context, pdfData, share: false);
                        }
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _exportPdf(
    BuildContext context,
    ExamResultPdfData pdfData, {
    required bool share,
  }) async {
    if (!context.mounted || _isGeneratingPdf) return;

    setState(() => _isGeneratingPdf = true);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  SizedBox(height: 16.h),
                  const Text('Generating PDF…'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    try {
      if (share) {
        await ExamResultPdfService.sharePdf(pdfData);
      } else {
        await ExamResultPdfService.printPdf(pdfData);
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              share ? 'PDF ready to save or share' : 'Print preview opened',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (mounted) {
        setState(() => _isGeneratingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
        actions: [
          TextButton.icon(
            onPressed:
                _pdfActionsEnabled ? () => _showPdfOptions(context) : null,
            icon: Icon(Icons.download_rounded, color: Colors.white, size: 20.r),
            label: Text(
              'PDF',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (submittedOffline)
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Text(
                  'Submitted offline. Your result is saved on this device and will upload when you reconnect.',
                  style: TextStyle(fontSize: 12.sp, color: Colors.orange.shade900),
                ),
              ),
            if (isCheated)
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  'This attempt was flagged for a proctoring violation and will not count for official ranking.',
                  style: TextStyle(fontSize: 12.sp, color: Colors.red.shade900),
                ),
              ),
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

            Text(
              'Question Review',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: SColor.textPrimary,
              ),
            ),

            SizedBox(height: 12.h),

            if (_reviewTopics.length > 1) ...[
              DropdownButtonFormField<String>(
                value: _selectedTopic,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Study topic',
                  prefixIcon: const Icon(Icons.topic_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                items: _reviewTopics
                    .map((topic) => DropdownMenuItem<String>(
                          value: topic,
                          child: Text(topic, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (topic) {
                  if (topic != null) setState(() => _selectedTopic = topic);
                },
              ),
              SizedBox(height: 10.h),
            ],

            Text(
              _selectedTopic == 'All topics'
                  ? '${exam.questions.length} questions'
                  : '${_filteredReviewQuestions.length} questions in $_selectedTopic',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 10.h),

            ..._filteredReviewQuestions.asMap().entries.map((entry) {
              final i = exam.questions.indexOf(entry.value);
              final q = entry.value;
              final userAnswer = answers[i];

              if (q.answerType == 'mcq') {
                return _McqReviewCard(
                  index: i,
                  question: q,
                  userAnswer: userAnswer?.toString(),
                  topicName: q.topicName,
                );
              } else {
                return _WrittenReviewCard(
                  index: i,
                  question: q,
                  userAnswer: userAnswer?.toString(),
                  topicName: q.topicName,
                );
              }
            }),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pdfActionsEnabled ? () => _showPdfOptions(context) : null,
        backgroundColor: SColor.primary,
        icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
        label: Text(
          'Download Result PDF',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14.sp,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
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
class _TopicBadge extends StatelessWidget {
  final String topic;

  const _TopicBadge(this.topic);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: SColor.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        topic,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: SColor.primary,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _McqReviewCard extends StatelessWidget {
  final int index;
  final dynamic question; // QuestionModel
  final String? userAnswer;
  final String? topicName;

  const _McqReviewCard({
    required this.index,
    required this.question,
    this.userAnswer,
    this.topicName,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedAnswer = normalizeMcqText(userAnswer);
    final bool isUnanswered = trimmedAnswer.isEmpty;
    final bool isCorrect =
        !isUnanswered && mcqAnswersMatch(trimmedAnswer, question.correctAnswer);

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

          if (topicName != null && topicName!.trim().isNotEmpty) ...[
            SizedBox(height: 8.h),
            _TopicBadge(topicName!),
          ],

          if (question.imageUrl != null && question.imageUrl!.trim().isNotEmpty) ...[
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

          SizedBox(height: 12.h),
          Divider(height: 1.h),
          SizedBox(height: 12.h),

          // MCQ Options
          ...question.options.map<Widget>((opt) {
            final bool isCorrectOpt =
                mcqAnswersMatch(opt, question.correctAnswer);
            final bool isUserOpt = mcqAnswersMatch(opt, userAnswer);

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
                    child: Builder(
                      builder: (context) {
                        final content = parseMcqOption(opt);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (content.hasImage)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6.r),
                                child: Image.network(
                                  content.imageUrl,
                                  height: 72.h,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Text(
                                    'Option image',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: textColor,
                                      fontWeight: isCorrectOpt || isUserOpt
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                            if (content.hasImage && content.hasText)
                              SizedBox(height: 6.h),
                            if (content.hasText)
                              MathFormulaWidget(
                                content: content.text,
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
                            if (!content.hasImage && !content.hasText)
                              MathFormulaWidget(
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
                          ],
                        );
                      },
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
  final String? topicName;

  const _WrittenReviewCard({
    required this.index,
    required this.question,
    this.userAnswer,
    this.topicName,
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
        if (topicName != null && topicName!.trim().isNotEmpty) ...[
          _TopicBadge(topicName!),
          SizedBox(height: 8.h),
        ],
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
