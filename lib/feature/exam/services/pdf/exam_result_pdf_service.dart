import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'exam_result_pdf_data.dart';
import 'pdf_font_registry.dart';
import 'pdf_layout_widgets.dart';

/// Orchestrates exam result PDF generation, printing, and sharing.
class ExamResultPdfService {
  ExamResultPdfService._();

  static Future<Uint8List> generatePdfBytes(ExamResultPdfData data) async {
    final fonts = await PdfFontRegistry.load();
    final pdf = pw.Document(
      title: 'Exam Result - ${data.exam.examName}',
      author: data.studentName,
      creator: 'MCQ Analysis App',
      theme: fonts.theme,
    );

    final generatedAt =
        DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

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
          examName: data.exam.examName,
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
          PdfLayoutWidgets.institutionalHeader(fonts: fonts, data: data),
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
    await Printing.layoutPdf(
      name: _fileName(data),
      onLayout: (_) => generatePdfBytes(data),
    );
  }

  static Future<void> sharePdf(ExamResultPdfData data) async {
    final bytes = await generatePdfBytes(data);
    await Printing.sharePdf(bytes: bytes, filename: _fileName(data));
  }

  static String _fileName(ExamResultPdfData data) {
    return 'result_${data.exam.examNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf';
  }
}
