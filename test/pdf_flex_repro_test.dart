import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:mcqanalysis/feature/exam/models/exam_model.dart';
import 'package:mcqanalysis/feature/exam/models/question_model.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/exam_result_pdf_data.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/exam_result_pdf_service.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_bangla_text_capture.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_content_renderer.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_font_registry.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_layout_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('MultiPage header Expanded with exam name image', () async {
    final fonts = await PdfFontRegistry.load();
    final examNameHeaderWidget = await PdfContentRenderer.renderPlainText(
      fonts: fonts,
      content: 'বাংলা পরীক্ষা Model Test-1 (Day 1, 2, 3)',
      fontSize: PdfLayoutWidgets.bodyFontSize,
      color: PdfColors.grey700,
      maxWidth: 400,
    );

    final pdf = pw.Document(theme: fonts.theme);
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 28),
        header: (context) => PdfLayoutWidgets.pageHeader(
          fonts: fonts,
          examNameWidget: examNameHeaderWidget,
          pageNumber: context.pageNumber,
          pageCount: 2,
        ),
        build: (context) => List.generate(
          40,
          (i) => pw.Container(
            height: 40,
            margin: const pw.EdgeInsets.only(bottom: 4),
            color: PdfColors.grey200,
          ),
        ),
      ),
    );
    await pdf.save();
  });

  test('full generatePdfBytes with many bangla questions', () async {
    final questions = List.generate(
      5,
      (i) => QuestionModel(
        id: 'q$i',
        questionId: i + 1,
        title: 'শিক্ষক নিবন্ধন প্রশ্ন $i: \\frac{a}{b}',
        description: 'বর্ণনা টেক্সট',
        type: 'math',
        answerType: 'mcq',
        marks: 1,
        options: ['বাংলা A', 'বাংলা B', r'$x^2$'],
        correctAnswer: 'বাংলা A',
        blanks: [],
      ),
    );

    final data = ExamResultPdfData(
      exam: ExamModel(
        id: '1',
        examName: 'বাংলা পরীক্ষা Model Test-1',
        examNumber: 1,
        examDateTime: DateTime(2026, 1, 1),
        durationMinutes: 60,
        totalMarks: 10,
        negativeMarks: 0.25,
        isStarted: true,
        isCompleted: true,
        isPublished: true,
        questions: questions,
      ),
      answers: {0: 'বাংলা A'},
      studentName: 'Student Name',
      correctAnswers: 1,
      wrongAnswers: 0,
      unanswered: 4,
      score: 1,
      totalScore: 5,
      isOnTime: true,
      negativeMarkPerWrong: 0.25,
    );

    await ExamResultPdfService.generatePdfBytes(data);
  });
}
