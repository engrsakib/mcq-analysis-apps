import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'exam_result_pdf_data.dart';
import 'pdf_bangla_text_capture.dart';
import 'pdf_content_renderer.dart';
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

    final fonts = await PdfFontRegistry.load();
    final pdf = pw.Document(
      title: 'Exam Result - ${data.exam.examName}',
      author: data.studentName,
      creator: 'MCQ Analysis App',
      theme: fonts.theme,
    );

    final generatedAt =
        DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    final examNameHeaderWidget = await PdfContentRenderer.renderPlainText(
      fonts: fonts,
      content: data.exam.examName,
      fontSize: 9,
      color: PdfColors.grey700,
      maxWidth: 400,
    );

    final institutionalHeader = await PdfLayoutWidgets.institutionalHeader(
      fonts: fonts,
      data: data,
    );

    final questionWidgets = await Future.wait(
      data.exam.questions.asMap().entries.map(
            (entry) => PdfLayoutWidgets.questionBlock(
              fonts: fonts,
              index: entry.key,
              question: entry.value,
              userAnswer: data.answers[entry.key]?.toString(),
            ),
          ),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 40, 36, 48),
        theme: fonts.theme,
        header: (context) => PdfLayoutWidgets.pageHeader(
          fonts: fonts,
          examNameWidget: examNameHeaderWidget,
          pageNumber: context.pageNumber,
          pageCount: context.pagesCount,
        ),
        footer: (context) => PdfLayoutWidgets.pageFooter(
          fonts: fonts,
          generatedAt: generatedAt,
          pageNumber: context.pageNumber,
          pageCount: context.pagesCount,
        ),
        build: (context) => [
          institutionalHeader,
          pw.SizedBox(height: 18),
          PdfLayoutWidgets.summarySection(fonts: fonts, data: data),
          pw.SizedBox(height: 22),
          PdfLayoutWidgets.sectionTitle(fonts, 'Question & Answer Sheet'),
          pw.SizedBox(height: 10),
          ...questionWidgets,
        ],
      ),
    );

    return pdf.save();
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
