import 'package:flutter/material.dart' show Color;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/question_model.dart';
import '../../utils/exam_score_calculator.dart';
import 'exam_result_pdf_data.dart';
import 'pdf_content_renderer.dart';
import 'pdf_font_registry.dart';
import 'pdf_math_renderer.dart';
import 'pdf_rich_text_builder.dart';

/// Reusable PDF layout blocks for exam result sheets.
class PdfLayoutWidgets {
  PdfLayoutWidgets._();

  static const primaryColor = PdfColor.fromInt(0xFF1565C0);
  static const successColor = PdfColor.fromInt(0xFF2E7D32);
  static const errorColor = PdfColor.fromInt(0xFFC62828);
  static const warningColor = PdfColor.fromInt(0xFFE65100);
  static const bgLight = PdfColor.fromInt(0xFFF5F5F5);
  static const headerBlue = Color(0xFF1565C0);

  static pw.Widget pageHeader({
    required PdfFontRegistry fonts,
    required pw.Widget examNameWidget,
    required int pageNumber,
    required int pageCount,
  }) {
    if (pageNumber == 1) return pw.SizedBox.shrink();

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: examNameWidget),
          pw.SizedBox(width: 8),
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'Page $pageNumber of $pageCount',
            fontSize: 9,
            color: PdfColors.grey700,
          ),
        ],
      ),
    );
  }

  static pw.Widget pageFooter({
    required PdfFontRegistry fonts,
    required String generatedAt,
    required int pageNumber,
    required int pageCount,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'Generated: $generatedAt',
            fontSize: 8,
            color: PdfColors.grey600,
          ),
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'Page $pageNumber / $pageCount',
            fontSize: 8,
            color: PdfColors.grey600,
          ),
        ],
      ),
    );
  }

  static Future<pw.Widget> institutionalHeader({
    required PdfFontRegistry fonts,
    required ExamResultPdfData data,
  }) async {
    final examNameWidget = await PdfContentRenderer.renderPlainText(
      fonts: fonts,
      content: data.exam.examName,
      fontSize: 13,
      color: PdfColors.white,
      backgroundColor: headerBlue,
      align: pw.TextAlign.center,
      maxWidth: 480,
    );

    final studentNameWidget = await PdfContentRenderer.renderPlainText(
      fonts: fonts,
      content: data.studentName,
      fontSize: 10,
      color: PdfColors.white,
      backgroundColor: headerBlue,
      maxWidth: 220,
    );

    pw.Widget? phoneWidget;
    if (data.studentPhone != null && data.studentPhone!.isNotEmpty) {
      phoneWidget = await PdfContentRenderer.renderPlainText(
        fonts: fonts,
        content: data.studentPhone!,
        fontSize: 10,
        color: PdfColors.white,
        backgroundColor: headerBlue,
        maxWidth: 220,
      );
    }

    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: primaryColor,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'EXAM RESULT REPORT',
            fontSize: 20,
            color: PdfColors.white,
            emphasize: true,
            align: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 8),
          examNameWidget,
          pw.SizedBox(height: 12),
          pw.Divider(color: PdfColors.white, height: 1),
          pw.SizedBox(height: 10),
          pw.Table(
            columnWidths: {
              0: const pw.FlexColumnWidth(),
              1: const pw.FlexColumnWidth(),
            },
            defaultVerticalAlignment: pw.TableCellVerticalAlignment.top,
            children: [
              pw.TableRow(
                children: [
                  _headerMetaCell(fonts, 'Student', studentNameWidget),
                  _headerMetaCell(
                    fonts,
                    'Exam No.',
                    PdfRichTextBuilder.build(
                      fonts: fonts,
                      content: '${data.exam.examNumber}',
                      fontSize: 10,
                      color: PdfColors.white,
                    ),
                  ),
                ],
              ),
              pw.TableRow(
                children: [
                  if (phoneWidget != null)
                    _headerMetaCell(fonts, 'Phone', phoneWidget)
                  else
                    pw.SizedBox(),
                  _headerMetaCell(
                    fonts,
                    'Date',
                    PdfRichTextBuilder.build(
                      fonts: fonts,
                      content: DateFormat('dd MMM yyyy').format(DateTime.now()),
                      fontSize: 10,
                      color: PdfColors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _headerMetaCell(
    PdfFontRegistry fonts,
    String label,
    pw.Widget valueWidget,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6, right: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: label,
            fontSize: 8,
            color: PdfColors.grey300,
          ),
          pw.SizedBox(height: 2),
          valueWidget,
        ],
      ),
    );
  }

  static pw.Widget summarySection({
    required PdfFontRegistry fonts,
    required ExamResultPdfData data,
  }) {
    final percentage = data.percentage;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            _statBox(
              fonts: fonts,
              label: 'Score',
              value:
                  '${ExamScoreCalculator.formatScore(data.score)} / ${data.totalScore}',
              color: primaryColor,
            ),
            pw.SizedBox(width: 10),
            _statBox(
              fonts: fonts,
              label: 'Percentage',
              value: '${percentage.toStringAsFixed(1)}%',
              color: percentage >= 50 ? successColor : errorColor,
            ),
            pw.SizedBox(width: 10),
            _statBox(
              fonts: fonts,
              label: 'Submission',
              value: data.isOnTime ? 'On Time' : 'Time Out',
              color: data.isOnTime ? successColor : warningColor,
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            color: bgLight,
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: PdfColors.grey300),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _miniStat(fonts, 'Total', '${data.exam.questions.length}'),
              _miniStat(fonts, 'Correct', '${data.correctAnswers}', successColor),
              _miniStat(fonts, 'Wrong', '${data.wrongAnswers}', errorColor),
              _miniStat(
                fonts,
                'Unanswered',
                '${data.unanswered}',
                warningColor,
              ),
            ],
          ),
        ),
        if (data.hasNegativeMarking) ...[
          pw.SizedBox(height: 12),
          _negativeMarkingSection(fonts: fonts, data: data),
        ],
      ],
    );
  }

  static pw.Widget _negativeMarkingSection({
    required PdfFontRegistry fonts,
    required ExamResultPdfData data,
  }) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.red50,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: PdfColors.red200),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'Negative Marking',
            fontSize: 12,
            color: errorColor,
            emphasize: true,
          ),
          pw.SizedBox(height: 8),
          _negativeRow(
            fonts,
            'Raw marks',
            ExamScoreCalculator.formatScore(data.rawMarks),
          ),
          _negativeRow(fonts, 'Wrong answers', '${data.wrongAnswers}'),
          _negativeRow(
            fonts,
            'Deduction per wrong',
            ExamScoreCalculator.formatScore(data.negativeMarkPerWrong),
          ),
          _negativeRow(
            fonts,
            'Total deducted',
            '-${ExamScoreCalculator.formatScore(data.totalDeduction)}',
            valueColor: errorColor,
          ),
          pw.Divider(color: PdfColors.red200, height: 14),
          _negativeRow(
            fonts,
            'Final score',
            ExamScoreCalculator.formatScore(data.score),
            valueColor: primaryColor,
            emphasize: true,
          ),
        ],
      ),
    );
  }

  static pw.Widget _negativeRow(
    PdfFontRegistry fonts,
    String label,
    String value, {
    PdfColor? valueColor,
    bool emphasize = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: label,
            fontSize: 10,
            color: PdfColors.grey800,
          ),
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: value,
            fontSize: 10,
            color: valueColor ?? PdfColors.grey900,
            emphasize: emphasize,
          ),
        ],
      ),
    );
  }

  static pw.Widget sectionTitle(PdfFontRegistry fonts, String title) {
    return PdfRichTextBuilder.build(
      fonts: fonts,
      content: title,
      fontSize: 14,
      color: primaryColor,
      emphasize: true,
    );
  }

  static pw.Widget _statBox({
    required PdfFontRegistry fonts,
    required String label,
    required String value,
    required PdfColor color,
  }) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: pw.BoxDecoration(
          color: color,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          children: [
            PdfRichTextBuilder.build(
              fonts: fonts,
              content: value,
              fontSize: 14,
              color: PdfColors.white,
              emphasize: true,
              align: pw.TextAlign.center,
            ),
            pw.SizedBox(height: 4),
            PdfRichTextBuilder.build(
              fonts: fonts,
              content: label,
              fontSize: 9,
              color: PdfColors.white,
              align: pw.TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _miniStat(
    PdfFontRegistry fonts,
    String label,
    String value, [
    PdfColor? color,
  ]) {
    return pw.Column(
      children: [
        PdfRichTextBuilder.build(
          fonts: fonts,
          content: value,
          fontSize: 16,
          color: color ?? primaryColor,
          emphasize: true,
        ),
        pw.SizedBox(height: 2),
        PdfRichTextBuilder.build(
          fonts: fonts,
          content: label,
          fontSize: 9,
          color: PdfColors.grey700,
        ),
      ],
    );
  }

  static Future<pw.Widget> questionBlock({
    required PdfFontRegistry fonts,
    required int index,
    required QuestionModel question,
    required String? userAnswer,
  }) async {
    if (question.answerType == 'mcq') {
      return _mcqQuestion(
        fonts: fonts,
        index: index,
        question: question,
        userAnswer: userAnswer,
      );
    }
    return _writtenQuestion(
      fonts: fonts,
      index: index,
      question: question,
      userAnswer: userAnswer,
    );
  }

  static Future<pw.Widget> _mcqQuestion({
    required PdfFontRegistry fonts,
    required int index,
    required QuestionModel question,
    required String? userAnswer,
  }) async {
    final trimmedAnswer = userAnswer?.trim();
    final isUnanswered = trimmedAnswer == null || trimmedAnswer.isEmpty;
    final isCorrect = !isUnanswered && trimmedAnswer == question.correctAnswer;
    final statusColor = isUnanswered
        ? warningColor
        : isCorrect
            ? successColor
            : errorColor;
    final statusLabel =
        isUnanswered ? 'Unanswered' : isCorrect ? 'Correct' : 'Incorrect';

    final titleWidget = await PdfMathRenderer.render(
      fonts: fonts,
      content: question.title,
      fontSize: 11,
      emphasize: true,
      maxWidth: 480,
    );

    pw.Widget? formulaWidget;
    if (question.mathFormula != null && question.mathFormula!.trim().isNotEmpty) {
      formulaWidget = await PdfMathRenderer.render(
        fonts: fonts,
        content: question.mathFormula!,
        fontSize: 10,
        color: PdfColors.blue900,
        maxWidth: 480,
      );
    }

    final optionWidgets = <pw.Widget>[];
    for (final entry in question.options.asMap().entries) {
      final option = entry.value;
      final optionLabel = String.fromCharCode(65 + entry.key);
      final isCorrectOpt = option == question.correctAnswer;
      final isUserOpt = option == trimmedAnswer;

      PdfColor border = PdfColors.grey300;
      PdfColor bg = PdfColors.white;
      String? marker;
      PdfColor? markerColor;

      if (isCorrectOpt) {
        border = successColor;
        bg = PdfColors.green50;
        marker = 'Correct';
        markerColor = successColor;
      } else if (isUserOpt && !isCorrect) {
        border = errorColor;
        bg = PdfColors.red50;
        marker = 'Your choice';
        markerColor = errorColor;
      }

      final optionText = await PdfMathRenderer.render(
        fonts: fonts,
        content: option,
        fontSize: 10,
        maxWidth: 420,
      );

      optionWidgets.add(
        pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 6),
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: pw.BoxDecoration(
            color: bg,
            border: pw.Border.all(color: border),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  PdfRichTextBuilder.build(
                    fonts: fonts,
                    content: '$optionLabel.',
                    fontSize: 10,
                    emphasize: true,
                  ),
                  pw.SizedBox(width: 6),
                  pw.Expanded(child: optionText),
                ],
              ),
              if (marker != null) ...[
                pw.SizedBox(height: 2),
                PdfRichTextBuilder.build(
                  fonts: fonts,
                  content: marker,
                  fontSize: 8,
                  color: markerColor!,
                ),
              ],
            ],
          ),
        ),
      );
    }

    pw.Widget? descriptionRow;
    if (question.description.trim().isNotEmpty) {
      descriptionRow = await _labelValueRow(
        fonts: fonts,
        label: 'Description',
        value: question.description,
      );
    }

    pw.Widget? yourAnswerRow;
    if (!isCorrect && !isUnanswered) {
      yourAnswerRow = await _labelValueRow(
        fonts: fonts,
        label: 'Your answer',
        value: trimmedAnswer ?? '-',
        labelColor: errorColor,
        valueColor: errorColor,
      );
    }

    final correctAnswerRow = await _labelValueRow(
      fonts: fonts,
      label: 'Correct answer',
      value: question.correctAnswer ?? '-',
      labelColor: successColor,
      valueColor: successColor,
    );

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _questionBadge(fonts, '${index + 1}'),
              pw.SizedBox(width: 8),
              pw.Expanded(child: titleWidget),
              pw.SizedBox(width: 6),
              _statusBadge(fonts, statusLabel, statusColor),
            ],
          ),
          if (descriptionRow != null) ...[
            pw.SizedBox(height: 6),
            descriptionRow,
          ],
          if (formulaWidget != null) ...[
            pw.SizedBox(height: 6),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue50,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: formulaWidget,
            ),
          ],
          pw.SizedBox(height: 8),
          ...optionWidgets,
          pw.SizedBox(height: 6),
          if (yourAnswerRow != null) yourAnswerRow,
          correctAnswerRow,
          pw.SizedBox(height: 4),
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'Marks: ${question.marks}',
            fontSize: 9,
            color: PdfColors.grey600,
          ),
        ],
      ),
    );
  }

  static Future<pw.Widget> _writtenQuestion({
    required PdfFontRegistry fonts,
    required int index,
    required QuestionModel question,
    required String? userAnswer,
  }) async {
    final trimmedAnswer = userAnswer?.trim();
    final isAnswered = trimmedAnswer != null && trimmedAnswer.isNotEmpty;
    final statusColor = isAnswered ? PdfColors.blue700 : warningColor;
    final statusLabel = isAnswered ? 'Answered' : 'Unanswered';

    final titleWidget = await PdfMathRenderer.render(
      fonts: fonts,
      content: '${question.title} [Written]',
      fontSize: 11,
      emphasize: true,
      maxWidth: 480,
    );

    pw.Widget? descriptionRow;
    if (question.description.trim().isNotEmpty) {
      descriptionRow = await _labelValueRow(
        fonts: fonts,
        label: 'Description',
        value: question.description,
      );
    }

    final answerRow = await _labelValueRow(
      fonts: fonts,
      label: 'Your answer',
      value: isAnswered ? trimmedAnswer! : '(No answer provided)',
      valueColor: isAnswered ? PdfColors.black : PdfColors.grey600,
    );

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blueGrey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _questionBadge(fonts, '${index + 1}', PdfColors.blueGrey100),
              pw.SizedBox(width: 8),
              pw.Expanded(child: titleWidget),
              pw.SizedBox(width: 6),
              _statusBadge(fonts, statusLabel, statusColor),
            ],
          ),
          if (descriptionRow != null) ...[
            pw.SizedBox(height: 6),
            descriptionRow,
          ],
          pw.SizedBox(height: 8),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: bgLight,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: answerRow,
          ),
          pw.SizedBox(height: 6),
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'Written answers are reviewed manually by the examiner.',
            fontSize: 8,
            color: PdfColors.blue700,
          ),
          pw.SizedBox(height: 4),
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'Marks: ${question.marks}',
            fontSize: 9,
            color: PdfColors.grey600,
          ),
        ],
      ),
    );
  }

  static pw.Widget _questionBadge(
    PdfFontRegistry fonts,
    String number, [
    PdfColor bg = PdfColors.grey200,
  ]) {
    return pw.Container(
      width: 22,
      height: 22,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        color: bg,
        borderRadius: pw.BorderRadius.circular(11),
      ),
      child: PdfRichTextBuilder.build(
        fonts: fonts,
        content: number,
        fontSize: 10,
        emphasize: true,
      ),
    );
  }

  static pw.Widget _statusBadge(
    PdfFontRegistry fonts,
    String label,
    PdfColor color,
  ) {
    return pw.Container(
      width: 72,
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: pw.BoxDecoration(
        color: color,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: PdfRichTextBuilder.build(
        fonts: fonts,
        content: label,
        fontSize: 7,
        color: PdfColors.white,
        align: pw.TextAlign.center,
      ),
    );
  }

  static Future<pw.Widget> _labelValueRow({
    required PdfFontRegistry fonts,
    required String label,
    required String value,
    PdfColor labelColor = PdfColors.grey700,
    PdfColor valueColor = PdfColors.black,
  }) async {
    final valueWidget = await PdfMathRenderer.render(
      fonts: fonts,
      content: value,
      fontSize: 9,
      color: valueColor,
      maxWidth: 460,
    );

    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: '$label: ',
            fontSize: 9,
            color: labelColor,
            emphasize: true,
          ),
          pw.Expanded(child: valueWidget),
        ],
      ),
    );
  }
}
