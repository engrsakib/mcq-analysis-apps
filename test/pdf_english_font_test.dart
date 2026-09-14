import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/exam/models/exam_model.dart';
import 'package:mcqanalysis/feature/exam/models/question_model.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/exam_result_pdf_data.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/exam_result_pdf_service.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_font_registry.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_rich_text_builder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PdfFontRegistry', () {
    test('uses Latin font for English-only content', () async {
      PdfFontRegistry.resetCache();
      final fonts = await PdfFontRegistry.load();

      final style = fonts.styleFor('Model Test-1 (30 cm)');
      expect(PdfFontRegistry.usesBanglaFont('Model Test-1 (30 cm)'), isFalse);
      expect(style.font, fonts.latin);
    });

    test('uses Bangla font for Bangla content', () async {
      PdfFontRegistry.resetCache();
      final fonts = await PdfFontRegistry.load();

      final style = fonts.styleFor('শিক্ষক');
      expect(style.font, fonts.bangla);
    });
  });

  group('PdfRichTextBuilder', () {
    test('builds English label widget without throwing', () async {
      PdfFontRegistry.resetCache();
      final fonts = await PdfFontRegistry.load();

      final widget = PdfRichTextBuilder.build(
        fonts: fonts,
        content: 'Overall Score: 45 / 50 (90.0%)',
      );

      expect(widget, isNotNull);
    });
  });

  test('generatePdfBytes renders English-only MCQ options', () async {
    PdfFontRegistry.resetCache();

    final questions = [
      QuestionModel(
        id: 'q1',
        questionId: 1,
        title: 'What is the perimeter of a square with side 7 cm?',
        description: '',
        type: 'general',
        answerType: 'mcq',
        marks: 1,
        options: ['21 cm', '27 cm', '28 cm', '30 cm'],
        correctAnswer: '28 cm',
        blanks: [],
      ),
      QuestionModel(
        id: 'q2',
        questionId: 2,
        title: 'Choose the correct formula for area of circle.',
        description: '',
        type: 'math',
        answerType: 'mcq',
        marks: 1,
        options: [r'$\pi r^2$', r'$2\pi r$', r'$\pi d$', r'$r^2$'],
        correctAnswer: r'$\pi r^2$',
        blanks: [],
      ),
    ];

    final data = ExamResultPdfData(
      exam: ExamModel(
        id: '1',
        examName: 'English Model Test 1',
        examNumber: 12,
        examDateTime: DateTime(2026, 3, 15, 10, 30),
        durationMinutes: 60,
        totalMarks: 2,
        negativeMarks: 0,
        isStarted: true,
        isCompleted: true,
        isPublished: true,
        questions: questions,
      ),
      answers: {0: '30 cm', 1: r'$\pi r^2$'},
      studentName: 'Test Student',
      studentPhone: '01700000000',
      correctAnswers: 1,
      wrongAnswers: 1,
      unanswered: 0,
      score: 0,
      totalScore: 2,
      isOnTime: true,
    );

    final bytes = await ExamResultPdfService.generatePdfBytes(data);
    expect(bytes.length, greaterThan(1000));
  });
}
