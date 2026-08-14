import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'exam_result_pdf_data.dart';
import 'pdf_bangla_text_capture.dart';
import 'pdf_content_renderer.dart';
import 'pdf_debug_log.dart';
import 'pdf_font_registry.dart';
import 'pdf_layout_widgets.dart';
import 'pdf_math_image_capture.dart';

/// Orchestrates exam result PDF generation, printing, and sharing.
class ExamResultPdfService {
  ExamResultPdfService._();

  static bool _isGenerating = false;

  static Future<Uint8List> generatePdfBytes(ExamResultPdfData data) async {
    PdfBanglaTextCapture.clearCache();
    PdfMathImageCapture.clearCache();

    // #region agent log
    PdfDebugLog.log(
      hypothesisId: 'ALL',
      location: 'exam_result_pdf_service.dart:start',
      message: 'PDF generation started',
      data: {'questionCount': data.exam.questions.length},
    );
    // #endregion

    final fonts = await PdfFontRegistry.load();
    final pdf = pw.Document(
      title: 'Exam Result - ${data.exam.examName}',
      author: data.studentName,
      creator: 'MCQ Analysis App',
      theme: fonts.theme,
    );

    final generatedAt =
        DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    final headerParts = await PdfLayoutWidgets.institutionalHeaderParts(
      fonts: fonts,
      data: data,
    );

    final questionParts = await Future.wait(
      data.exam.questions.asMap().entries.map(
            (entry) => PdfLayoutWidgets.questionBlockParts(
              fonts: fonts,
              index: entry.key,
              question: entry.value,
              userAnswer: data.answers[entry.key]?.toString(),
              negativeMarkPerWrong: data.negativeMarkPerWrong,
            ),
          ),
    );

    final flatQuestionCount =
        questionParts.fold<int>(0, (sum, parts) => sum + parts.length);

    // #region agent log
    PdfDebugLog.log(
      hypothesisId: 'D',
      location: 'exam_result_pdf_service.dart:widgets-built',
      message: 'Widgets built, starting save',
      data: {
        'questionCount': data.exam.questions.length,
        'flatWidgetCount': flatQuestionCount,
        'headerParts': headerParts.length,
      },
    );
    // #endregion

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 28),
        theme: fonts.theme,
        footer: (context) => PdfLayoutWidgets.pageFooter(
          fonts: fonts,
          generatedAt: generatedAt,
          pageNumber: context.pageNumber,
          pageCount: context.pagesCount,
        ),
        build: (context) => [
          ...headerParts,
          pw.SizedBox(height: 10),
          ...PdfLayoutWidgets.summarySectionParts(fonts: fonts, data: data),
          pw.SizedBox(height: 12),
          PdfLayoutWidgets.sectionTitle(fonts, 'Question & Answer Sheet'),
          pw.SizedBox(height: 6),
          ...questionParts.expand((parts) => parts),
        ],
      ),
    );

    try {
      final bytes = await pdf.save();
      // #region agent log
      PdfDebugLog.log(
        hypothesisId: 'ALL',
        location: 'exam_result_pdf_service.dart:save-ok',
        message: 'PDF save succeeded',
        data: {'byteLength': bytes.length},
      );
      // #endregion
      return bytes;
    } catch (e, st) {
      // #region agent log
      PdfDebugLog.log(
        hypothesisId: 'ALL',
        location: 'exam_result_pdf_service.dart:save-fail',
        message: 'PDF save failed',
        data: {
          'error': e.toString(),
          'stack': st.toString().split('\n').take(8).join(' | '),
        },
      );
      // #endregion
      rethrow;
    }
  }

  static Future<void> printPdf(ExamResultPdfData data) async {
    if (_isGenerating) return;

    _isGenerating = true;
    try {
      final bytes = await generatePdfBytes(data);
      await Printing.layoutPdf(
        name: _fileName(data),
        onLayout: (_) async => bytes,
      );
    } finally {
      _isGenerating = false;
    }
  }

  static Future<void> sharePdf(ExamResultPdfData data) async {
    if (_isGenerating) return;

    _isGenerating = true;
    try {
      final bytes = await generatePdfBytes(data);
      await Printing.sharePdf(bytes: bytes, filename: _fileName(data));
    } finally {
      _isGenerating = false;
    }
  }

  static String _fileName(ExamResultPdfData data) {
    return 'result_${data.exam.examNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf';
  }
}
