import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/question_model.dart';
import '../../utils/exam_score_calculator.dart';
import '../../utils/mcq_answer_utils.dart';
import 'pdf_network_image.dart';
import '../../../../core/utils/exam_number_format.dart';
import 'exam_result_pdf_data.dart';
import 'pdf_content_renderer.dart';
import 'pdf_font_registry.dart';
import 'pdf_layout_safety.dart';
import 'pdf_layout_widgets.dart';
import 'pdf_math_renderer.dart';
import 'pdf_rich_text_builder.dart';

/// Compact two-column exam-paper style layout for result PDFs.
class PdfTwoColumnLayout {
  PdfTwoColumnLayout._();

  static const banglaOptionLabels = ['ক', 'খ', 'গ', 'ঘ'];
  static const columnGap = 14.0;
  static const compactFontSize = 8.5;
  static const inlineImageMaxHeight = 72.0;
  static const blockImageMaxHeight = 140.0;

  static double get _pageWidth => PdfLayoutWidgets.pageContentWidth;

  static double get columnContentWidth =>
      PdfLayoutSafety.clampWidth((_pageWidth - columnGap) / 2, min: 120);

  static double get _optionGridCellWidth =>
      PdfLayoutSafety.clampWidth((columnContentWidth - 8) / 2, min: 50);

  static double get _optionTextMaxWidth =>
      PdfLayoutSafety.clampWidth(_optionGridCellWidth - 18, min: 30);

  static double get _titleTextMaxWidth =>
      PdfLayoutSafety.clampWidth(columnContentWidth - 18, min: 80);

  static pw.Widget _boundedContent(pw.Widget child, {required double maxWidth}) {
    return PdfLayoutSafety.nonZero(
      child: child,
      maxWidth: maxWidth,
      minWidth: 1,
    );
  }

  /// First-page header: exam name, date, time, score.
  static Future<List<pw.Widget>> examReportHeaderParts({
    required PdfFontRegistry fonts,
    required ExamResultPdfData data,
  }) async {
    final examDate = DateFormat('dd MMM yyyy').format(data.exam.examDateTime);
    final examTime = DateFormat('hh:mm a').format(data.exam.examDateTime);
    final generatedAt = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    final examNameWidget = await PdfContentRenderer.renderPlainText(
      fonts: fonts,
      content: data.exam.examName,
      fontSize: 12,
      color: PdfColors.black,
      emphasize: true,
      align: pw.TextAlign.center,
      maxWidth: _pageWidth,
      maxHeight: 44,
    );

    final studentLine = data.studentPhone != null && data.studentPhone!.isNotEmpty
        ? '${data.studentName}  |  ${data.studentPhone}'
        : data.studentName;

    return [
      pw.Container(
        width: _pageWidth,
        padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey400, width: 0.8),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: _pageWidth - 16,
              child: pw.Center(
                child: _boundedContent(examNameWidget, maxWidth: _pageWidth - 16),
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Divider(color: PdfColors.grey300, height: 1),
            pw.SizedBox(height: 6),
            _metaRow(
              fonts,
              'Date',
              examDate,
              'Time',
              examTime,
            ),
            pw.SizedBox(height: 4),
            _metaRow(
              fonts,
              'Duration',
              '${data.exam.durationMinutes} min',
              'Submitted',
              data.isOnTime ? 'On Time' : 'Time Out',
              valueColorRight:
                  data.isOnTime ? PdfLayoutWidgets.successColor : PdfLayoutWidgets.warningColor,
            ),
            pw.SizedBox(height: 4),
            pw.Container(
              width: _pageWidth - 16,
              padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              decoration: pw.BoxDecoration(
                color: PdfLayoutWidgets.bgLight,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  PdfRichTextBuilder.build(
                    fonts: fonts,
                    content: 'Overall Score',
                    fontSize: compactFontSize,
                    color: PdfColors.grey800,
                    emphasize: true,
                  ),
                  PdfRichTextBuilder.build(
                    fonts: fonts,
                    content:
                        '${ExamScoreCalculator.formatScore(data.displayScore)} / ${data.totalScore}  (${data.percentage.toStringAsFixed(1)}%)',
                    fontSize: 10,
                    color: PdfLayoutWidgets.primaryColor,
                    emphasize: true,
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 4),
            _statsLine(fonts, data),
            pw.SizedBox(height: 4),
            PdfRichTextBuilder.build(
              fonts: fonts,
              content: 'Student: $studentLine',
              fontSize: compactFontSize,
              color: PdfColors.grey700,
            ),
            pw.SizedBox(height: 2),
            PdfRichTextBuilder.build(
              fonts: fonts,
              content:
                  'Exam No: ${ExamNumberFormat.format(data.exam.examNumber)}  |  Generated: $generatedAt',
              fontSize: 7.5,
              color: PdfColors.grey600,
            ),
          ],
        ),
      ),
    ];
  }

  static pw.Widget _metaRow(
    PdfFontRegistry fonts,
    String labelLeft,
    String valueLeft,
    String labelRight,
    String valueRight, {
    PdfColor? valueColorRight,
  }) {
    final halfWidth = PdfLayoutSafety.clampWidth((_pageWidth - 16 - columnGap) / 2, min: 100);

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: halfWidth,
          child: _labelValue(fonts, labelLeft, valueLeft),
        ),
        pw.SizedBox(width: columnGap),
        pw.SizedBox(
          width: halfWidth,
          child: _labelValue(
            fonts,
            labelRight,
            valueRight,
            valueColor: valueColorRight,
          ),
        ),
      ],
    );
  }

  static pw.Widget _labelValue(
    PdfFontRegistry fonts,
    String label,
    String value, {
    PdfColor? valueColor,
  }) {
    return pw.Wrap(
      spacing: 2,
      runSpacing: 1,
      children: [
        PdfRichTextBuilder.build(
          fonts: fonts,
          content: '$label:',
          fontSize: compactFontSize,
          color: PdfColors.grey600,
        ),
        PdfRichTextBuilder.build(
          fonts: fonts,
          content: value,
          fontSize: compactFontSize,
          color: valueColor ?? PdfColors.black,
          emphasize: valueColor != null,
        ),
      ],
    );
  }

  static pw.Widget _statsLine(PdfFontRegistry fonts, ExamResultPdfData data) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _miniStat(fonts, 'Total', '${data.exam.questions.length}'),
        _miniStat(
          fonts,
          'Correct',
          '${data.correctAnswers}',
          PdfLayoutWidgets.successColor,
        ),
        _miniStat(
          fonts,
          'Wrong',
          '${data.wrongAnswers}',
          PdfLayoutWidgets.errorColor,
        ),
        _miniStat(
          fonts,
          'Skipped',
          '${data.unanswered}',
          PdfLayoutWidgets.warningColor,
        ),
      ],
    );
  }

  static pw.Widget _miniStat(
    PdfFontRegistry fonts,
    String label,
    String value, [
    PdfColor color = PdfLayoutWidgets.primaryColor,
  ]) {
    return pw.Column(
      children: [
        PdfRichTextBuilder.build(
          fonts: fonts,
          content: value,
          fontSize: 9,
          color: color,
          emphasize: true,
        ),
        PdfRichTextBuilder.build(
          fonts: fonts,
          content: label,
          fontSize: 7,
          color: PdfColors.grey600,
        ),
      ],
    );
  }

  /// Builds the full question sheet using a two-column grid.
  static Future<List<pw.Widget>> buildQuestionSheet({
    required PdfFontRegistry fonts,
    required ExamResultPdfData data,
  }) async {
    final widgets = <pw.Widget>[
      PdfLayoutWidgets.sectionTitle(fonts, 'Question & Answer Review'),
      pw.SizedBox(height: 6),
      _legend(fonts),
      pw.SizedBox(height: 8),
    ];

    final questions = data.exam.questions;
    var index = 0;

    while (index < questions.length) {
      final question = questions[index];

      if (question.answerType == 'written') {
        widgets.add(
          await _writtenQuestionBlock(
            fonts: fonts,
            index: index,
            question: question,
            userAnswer: data.answers[index]?.toString(),
          ),
        );
        widgets.add(pw.SizedBox(height: 8));
        index++;
        continue;
      }

      final left = await _compactMcqBlock(
        fonts: fonts,
        index: index,
        question: question,
        userAnswer: data.answers[index]?.toString(),
      );

      pw.Widget? right;
      final nextIndex = index + 1;
      if (nextIndex < questions.length &&
          questions[nextIndex].answerType == 'mcq') {
        right = await _compactMcqBlock(
          fonts: fonts,
          index: nextIndex,
          question: questions[nextIndex],
          userAnswer: data.answers[nextIndex]?.toString(),
        );
        index += 2;
      } else {
        index += 1;
      }

      widgets.add(_questionRow(left: left, right: right));
      widgets.add(pw.SizedBox(height: 10));
    }

    if (data.hasNegativeMarking) {
      widgets.add(pw.SizedBox(height: 4));
      widgets.add(
        PdfLayoutWidgets.negativeMarkingSection(fonts: fonts, data: data),
      );
    }

    return widgets;
  }

  static pw.Widget _questionRow({
    required pw.Widget left,
    pw.Widget? right,
  }) {
    final children = <pw.Widget>[
      PdfLayoutSafety.columnSlot(width: columnContentWidth, child: left),
    ];

    if (right != null) {
      children
        ..add(pw.SizedBox(width: columnGap))
        ..add(PdfLayoutSafety.columnSlot(width: columnContentWidth, child: right));
    } else {
      children
        ..add(pw.SizedBox(width: columnGap))
        ..add(PdfLayoutSafety.placeholder(width: columnContentWidth));
    }

    return pw.SizedBox(
      width: _pageWidth,
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  static pw.Widget _legend(PdfFontRegistry fonts) {
    return pw.Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        _legendDot(fonts, 'Correct', PdfLayoutWidgets.successColor),
        _legendDot(fonts, 'Wrong choice', PdfLayoutWidgets.errorColor),
        PdfRichTextBuilder.build(
          fonts: fonts,
          content: 'Black = unselected options',
          fontSize: 7.5,
          color: PdfColors.grey600,
        ),
      ],
    );
  }

  static pw.Widget _legendDot(
    PdfFontRegistry fonts,
    String label,
    PdfColor color,
  ) {
    return pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        pw.Container(
          width: 8,
          height: 8,
          decoration: pw.BoxDecoration(color: color, shape: pw.BoxShape.circle),
        ),
        pw.SizedBox(width: 4),
        PdfRichTextBuilder.build(
          fonts: fonts,
          content: label,
          fontSize: 7.5,
          color: color,
        ),
      ],
    );
  }

  static Future<pw.Widget> _compactMcqBlock({
    required PdfFontRegistry fonts,
    required int index,
    required QuestionModel question,
    required String? userAnswer,
  }) async {
    final trimmedAnswer = userAnswer?.trim();

    final titleWidget = await PdfMathRenderer.render(
      fonts: fonts,
      content: question.title,
      fontSize: compactFontSize,
      color: PdfColors.black,
      emphasize: true,
      maxWidth: _titleTextMaxWidth,
      maxHeight: inlineImageMaxHeight,
    );

    pw.Widget? formulaWidget;
    if (question.mathFormula != null && question.mathFormula!.trim().isNotEmpty) {
      formulaWidget = await PdfMathRenderer.render(
        fonts: fonts,
        content: question.mathFormula!,
        fontSize: compactFontSize,
        color: PdfColors.black,
        maxWidth: _titleTextMaxWidth,
        maxHeight: blockImageMaxHeight,
      );
    }

    final optionWidgets = await _buildOptions(
      fonts: fonts,
      question: question,
      trimmedAnswer: trimmedAnswer,
    );

    pw.Widget? questionImageWidget;
    if (question.imageUrl != null && question.imageUrl!.trim().isNotEmpty) {
      questionImageWidget = await PdfNetworkImage.embed(
        question.imageUrl!,
        maxWidth: _titleTextMaxWidth,
        maxHeight: blockImageMaxHeight,
      );
    }

    return pw.Container(
      width: columnContentWidth,
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              PdfRichTextBuilder.build(
                fonts: fonts,
                content: '${index + 1}.',
                fontSize: compactFontSize,
                color: PdfColors.black,
                emphasize: true,
              ),
              pw.SizedBox(width: 4),
              pw.SizedBox(
                width: _titleTextMaxWidth,
                child: _boundedContent(titleWidget, maxWidth: _titleTextMaxWidth),
              ),
            ],
          ),
          if (questionImageWidget != null) ...[
            pw.SizedBox(height: 3),
            _boundedContent(questionImageWidget, maxWidth: _titleTextMaxWidth),
          ],
          if (formulaWidget != null) ...[
            pw.SizedBox(height: 3),
            _boundedContent(formulaWidget, maxWidth: _titleTextMaxWidth),
          ],
          pw.SizedBox(height: 4),
          optionWidgets,
        ],
      ),
    );
  }

  static Future<pw.Widget> _buildOptions({
    required PdfFontRegistry fonts,
    required QuestionModel question,
    required String? trimmedAnswer,
  }) async {
    final options = question.options;
    final useGrid = options.length == 4 &&
        options.every((opt) => mcqOptionDisplayText(opt).length <= 48);

    final cells = <pw.Widget>[];
    for (final entry in options.asMap().entries) {
      cells.add(
        await _optionCell(
          fonts: fonts,
          label: entry.key < banglaOptionLabels.length
              ? banglaOptionLabels[entry.key]
              : String.fromCharCode(65 + entry.key),
          text: entry.value,
          question: question,
          trimmedAnswer: trimmedAnswer,
        ),
      );
    }

    if (useGrid) {
      return pw.Table(
        columnWidths: {
          0: pw.FixedColumnWidth(_optionGridCellWidth),
          1: pw.FixedColumnWidth(_optionGridCellWidth),
        },
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.top,
        children: [
          pw.TableRow(children: [cells[0], cells[1]]),
          pw.TableRow(children: [cells[2], cells[3]]),
        ],
      );
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: cells
          .map((cell) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: cell,
              ))
          .toList(),
    );
  }

  static Future<pw.Widget> _optionCell({
    required PdfFontRegistry fonts,
    required String label,
    required String text,
    required QuestionModel question,
    required String? trimmedAnswer,
  }) async {
    final isCorrectOpt = text == question.correctAnswer;
    final isUserWrongOpt =
        text == trimmedAnswer && trimmedAnswer != question.correctAnswer;

    final color = isCorrectOpt
        ? PdfLayoutWidgets.successColor
        : isUserWrongOpt
            ? PdfLayoutWidgets.errorColor
            : PdfColors.black;

    final optionBody = await PdfNetworkImage.buildMcqOptionBody(
      optionValue: text,
      maxWidth: _optionTextMaxWidth,
      maxHeight: inlineImageMaxHeight,
      renderText: (content) => PdfMathRenderer.render(
        fonts: fonts,
        content: content,
        fontSize: compactFontSize,
        color: color,
        emphasize: isCorrectOpt || isUserWrongOpt,
        maxWidth: _optionTextMaxWidth,
        maxHeight: inlineImageMaxHeight,
      ),
    );

    return pw.SizedBox(
      width: _optionGridCellWidth,
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: '($label)',
            fontSize: compactFontSize,
            color: color,
            emphasize: true,
          ),
          pw.SizedBox(width: 3),
          pw.SizedBox(
            width: _optionTextMaxWidth,
            child: _boundedContent(optionBody, maxWidth: _optionTextMaxWidth),
          ),
        ],
      ),
    );
  }

  static Future<pw.Widget> _writtenQuestionBlock({
    required PdfFontRegistry fonts,
    required int index,
    required QuestionModel question,
    required String? userAnswer,
  }) async {
    final trimmedAnswer = userAnswer?.trim();
    final isAnswered = trimmedAnswer != null && trimmedAnswer.isNotEmpty;

    final titleWidget = await PdfMathRenderer.render(
      fonts: fonts,
      content: '${question.title} [Written]',
      fontSize: compactFontSize,
      color: PdfColors.black,
      emphasize: true,
      maxWidth: _pageWidth - 16,
      maxHeight: inlineImageMaxHeight,
    );

    final answerWidget = await PdfMathRenderer.render(
      fonts: fonts,
      content: isAnswered ? trimmedAnswer : '(No answer provided)',
      fontSize: compactFontSize,
      color: isAnswered ? PdfColors.black : PdfColors.grey600,
      maxWidth: _pageWidth - 16,
      maxHeight: blockImageMaxHeight,
    );

    pw.Widget? questionImageWidget;
    if (question.imageUrl != null && question.imageUrl!.trim().isNotEmpty) {
      questionImageWidget = await PdfNetworkImage.embed(
        question.imageUrl!,
        maxWidth: _pageWidth - 32,
        maxHeight: blockImageMaxHeight,
      );
    }

    return pw.Container(
      width: _pageWidth,
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blueGrey300, width: 0.6),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              PdfRichTextBuilder.build(
                fonts: fonts,
                content: '${index + 1}.',
                fontSize: compactFontSize,
                color: PdfColors.black,
                emphasize: true,
              ),
              pw.SizedBox(width: 4),
              pw.SizedBox(
                width: _pageWidth - 32,
                child: _boundedContent(titleWidget, maxWidth: _pageWidth - 32),
              ),
            ],
          ),
          if (questionImageWidget != null) ...[
            pw.SizedBox(height: 4),
            _boundedContent(questionImageWidget, maxWidth: _pageWidth - 32),
          ],
          pw.SizedBox(height: 4),
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'Your answer:',
            fontSize: compactFontSize,
            color: PdfColors.grey700,
            emphasize: true,
          ),
          pw.SizedBox(height: 2),
          _boundedContent(answerWidget, maxWidth: _pageWidth - 32),
          pw.SizedBox(height: 3),
          PdfRichTextBuilder.build(
            fonts: fonts,
            content: 'Written answers are reviewed manually. Marks: ${question.marks}',
            fontSize: 7.5,
            color: PdfColors.blueGrey700,
          ),
        ],
      ),
    );
  }
}
