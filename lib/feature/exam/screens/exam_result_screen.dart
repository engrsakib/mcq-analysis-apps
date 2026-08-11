import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
// নতুন প্যাকেজ ইম্পোর্ট করা হলো
import 'package:bangla_pdf_fixer/bangla_pdf_fixer.dart';
import '../../../core/theme/SColor.dart';
import '../models/exam_model.dart';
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
    final int score = args['score'] as int;
    final int totalScore = args['total_score'] as int;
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
        actions: [
          TextButton.icon(
            onPressed: () => _downloadPdf(
              context,
              exam: exam,
              answers: answers,
              correctAnswers: correctAnswers,
              wrongAnswers: wrongAnswers,
              unanswered: unanswered,
              score: score,
              totalScore: totalScore,
              isOnTime: isOnTime,
              percentage: percentage,
            ),
            icon: Icon(Icons.download_rounded,
                color: Colors.white, size: 20.r),
            label: Text(
              'PDF',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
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

      // ── Download FAB ─────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _downloadPdf(
          context,
          exam: exam,
          answers: answers,
          correctAnswers: correctAnswers,
          wrongAnswers: wrongAnswers,
          unanswered: unanswered,
          score: score,
          totalScore: totalScore,
          isOnTime: isOnTime,
          percentage: percentage,
        ),
        backgroundColor: SColor.primary,
        icon: Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
        label: Text(
          'Download Result PDF',
          style:
          TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // ── PDF Generation ────────────────────────────────────────────────────
  // ── PDF Generation ────────────────────────────────────────────────────
  Future<void> _downloadPdf(
      BuildContext context, {
        required ExamModel exam,
        required Map<int, dynamic> answers,
        required int correctAnswers,
        required int wrongAnswers,
        required int unanswered,
        required int score,
        required int totalScore,
        required bool isOnTime,
        required double percentage,
      }) async {
    try {
      // Step 1: ফন্ট ম্যানেজার ইনিশিয়ালাইজ করা (বাধ্যতামূলক)
      await BanglaFontManager().initialize();

      final pdf = pw.Document();

      // ── Helper colors ──
      const primaryColor = PdfColor.fromInt(0xFF1565C0);
      const successColor = PdfColor.fromInt(0xFF2E7D32);
      const errorColor = PdfColor.fromInt(0xFFC62828);
      const warningColor = PdfColor.fromInt(0xFFE65100);
      const bgLight = PdfColor.fromInt(0xFFF5F5F5);

      // ── Page 1: Summary ───────────────────────────────────────────────
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context ctx) {
            return pw.Column(
              crossAxisAlignment://crossAxisAlignment
              pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(24),
                  decoration: pw.BoxDecoration(
                    color: primaryColor,
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Column(
                    crossAxisAlignment://crossAxisAlignment
                    pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text(
                        'EXAM RESULT',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      // পরীক্ষার নাম (বাংলা)
                      BanglaText(
                        exam.examName,
                        fontType: BanglaFontType.kalpurush,
                        fontSize: 14,
                        color: PdfColors.white,
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 24),

                // Score summary row
                pw.Row(
                  children: [
                    _pdfStatBox('Score', '$score / $totalScore', primaryColor),
                    pw.SizedBox(width: 12),
                    _pdfStatBox(
                      'Percentage',
                      '${percentage.toStringAsFixed(1)}%',
                      percentage >= 50 ? successColor : errorColor,
                    ),
                    pw.SizedBox(width: 12),
                    _pdfStatBox(
                      'Status',
                      isOnTime ? 'On Time' : 'Time Out',
                      isOnTime ? successColor : warningColor,
                    ),
                  ],
                ),

                pw.SizedBox(height: 16),

                // Question stats
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color: bgLight,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Row(
                    mainAxisAlignment://mainAxisAlignment
                    pw.MainAxisAlignment.spaceAround,
                    children: [
                      _pdfMiniStat('Total', '${exam.questions.length}', PdfColors.blue),
                      _pdfMiniStat('Correct', '$correctAnswers', PdfColors.green),
                      _pdfMiniStat('Wrong', '$wrongAnswers', PdfColors.red),
                      _pdfMiniStat('Unanswered', '$unanswered', PdfColors.orange),
                    ],
                  ),
                ),

                pw.SizedBox(height: 24),
                pw.Divider(color: PdfColors.grey300),
                pw.SizedBox(height: 16),

                // Question review in PDF
                pw.Text(
                  'Question Review',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                pw.SizedBox(height: 12),

                ...exam.questions.asMap().entries.map((entry) {
                  final i = entry.key;
                  final q = entry.value;
                  final userAnswer = answers[i]?.toString();

                  if (q.answerType == 'mcq') {
                    final isCorrect = userAnswer == q.correctAnswer;
                    final isUnanswered = userAnswer == null;
                    final statusColor = isUnanswered
                        ? warningColor
                        : isCorrect
                        ? successColor
                        : errorColor;
                    final statusLabel = isUnanswered
                        ? 'Unanswered'
                        : isCorrect
                        ? 'Correct'
                        : 'Wrong';

                    return pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 12),
                      padding: const pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey300),
                        borderRadius: pw.BorderRadius.circular(8),
                      ),
                      child: pw.Column(
                        crossAxisAlignment://crossAxisAlignment
                        pw.CrossAxisAlignment.start,
                        children: [
                          pw.Row(
                            mainAxisAlignment://mainAxisAlignment
                            pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Expanded(
                                // RangeError এড়াতে ইংরেজি নাম্বার পার্ট এবং বাংলা টাইটেল আলাদা Row-তে দেওয়া হয়েছে
                                child: pw.Row(
                                  children: [
                                    pw.Text(
                                      'Q${i + 1}. ',
                                      style: pw.TextStyle(
                                          fontSize: 11,
                                          fontWeight: pw.FontWeight.bold),
                                    ),
                                    pw.Expanded(
                                      child: BanglaText(
                                        q.title,
                                        fontType: BanglaFontType.kalpurush,
                                        fontSize: 11,
                                        fontWeight: pw.FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              pw.SizedBox(width: 8),
                              pw.Container(
                                padding: const pw.EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: pw.BoxDecoration(
                                  color: statusColor,
                                  borderRadius: pw.BorderRadius.circular(4),
                                ),
                                child: pw.Text(
                                  statusLabel,
                                  style: const pw.TextStyle(
                                      color: PdfColors.white, fontSize: 9),
                                ),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 6),

                          // অপশনগুলোর টেক্সট ভিউ ফিক্স
                          if (!isCorrect && !isUnanswered)
                            pw.Row(
                              children: [
                                pw.Text('Your answer: ', style: const pw.TextStyle(color: PdfColors.red, fontSize: 10)),
                                pw.Expanded(
                                  child: BanglaText(
                                    userAnswer ?? '-',
                                    fontType: BanglaFontType.kalpurush,
                                    fontSize: 10,
                                    color: PdfColors.red,
                                  ),
                                ),
                              ],
                            ),
                          pw.Row(
                            children: [
                              pw.Text('Correct answer: ', style: const pw.TextStyle(color: PdfColors.green, fontSize: 10)),
                              pw.Expanded(
                                child: BanglaText(
                                  q.correctAnswer ?? '-',
                                  fontType: BanglaFontType.kalpurush,
                                  fontSize: 10,
                                  color: PdfColors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  } else {
                    // Written Question
                    return pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 12),
                      padding: const pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.blueGrey200),
                        borderRadius: pw.BorderRadius.circular(8),
                      ),
                      child: pw.Column(
                        crossAxisAlignment://crossAxisAlignment
                        pw.CrossAxisAlignment.start,
                        children: [
                          pw.Row(
                            children: [
                              pw.Text(
                                'Q${i + 1}. ',
                                style: pw.TextStyle(
                                    fontSize: 11,
                                    fontWeight: pw.FontWeight.bold),
                              ),
                              pw.Expanded(
                                child: BanglaText(
                                  '${q.title} [Written]',
                                  fontType: BanglaFontType.kalpurush,
                                  fontSize: 11,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 6),
                          pw.Row(
                            children: [
                              pw.Text('Your answer: ', style: const pw.TextStyle(fontSize: 10)),
                              pw.Expanded(
                                child: BanglaText(
                                  userAnswer ?? '(No answer)',
                                  fontType: BanglaFontType.kalpurush,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }
                }),
              ],
            );
          },
        ),
      );

      // ── Save file ─────────────────────────────────────────────────────
      final dir = await getApplicationDocumentsDirectory();
      final filePath =
          '${dir.path}/result_${exam.examNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      // Open the file
      await OpenFile.open(filePath);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('PDF downloaded successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        print('Error generating PDF: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  pw.Widget _pdfStatBox(String label, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(14),
        decoration: pw.BoxDecoration(
          color: color,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          children: [
            pw.Text(
              value,
              style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              label,
              style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _pdfMiniStat(String label, String value, PdfColor color) {
    return pw.Column(
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(
              fontSize: 20, fontWeight: pw.FontWeight.bold, color: color),
        ),
        pw.SizedBox(height: 4),
        pw.Text(label,
            style:
            const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
      ],
    );
  }
}

// ── Score Summary Card ───────────────────────────────────────────────────────
class _ScoreCard extends StatelessWidget {
  final String examName;
  final int score;
  final int totalScore;
  final double percentage;
  final int correctAnswers;
  final int wrongAnswers;
  final int unanswered;
  final bool isOnTime;

  const _ScoreCard({
    required this.examName,
    required this.score,
    required this.totalScore,
    required this.percentage,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.unanswered,
    required this.isOnTime,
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
                    '$score / $totalScore',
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