import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/exam/models/exam_model.dart';
import 'package:mcqanalysis/feature/exam/models/question_model.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/exam_result_pdf_data.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/exam_result_pdf_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generatePdfBytes with 100 questions and tall LaTeX', () async {
    final questions = List.generate(
      100,
      (i) => QuestionModel(
        id: 'q$i',
        questionId: i + 1,
        title: i >= 62 && i <= 68
            ? r'$\displaystyle\int_{0}^{\infty}\frac{x^{2n}}{(1+x^2)^n}dx$'
            : 'Question $i: \\frac{a}{b} + x^2',
        description: 'Description for question $i',
        type: 'math',
        answerType: 'mcq',
        marks: 1,
        options: [
          r'Option A $\frac{1}{2}$',
          r'Option B $x^2$',
          r'Option C $\sqrt{2}$',
          r'Option D $\alpha+\beta$',
        ],
        correctAnswer: r'Option A $\frac{1}{2}$',
        mathFormula: i % 10 == 0
            ? r'$\displaystyle\sum_{k=1}^{n} k^2 = \frac{n(n+1)(2n+1)}{6}$'
            : null,
        blanks: [],
      ),
    );

    final data = ExamResultPdfData(
      exam: ExamModel(
        id: '1',
        examName: 'বাংলা পরীক্ষা Model Test-1 (Day 1, 2, 3)',
        examNumber: 1,
        examDateTime: DateTime(2026, 1, 1),
        durationMinutes: 120,
        totalMarks: 100,
        negativeMarks: 0.25,
        isStarted: true,
        isCompleted: true,
        isPublished: true,
        questions: questions,
      ),
      answers: {for (var i = 0; i < 100; i++) i: r'Option A $\frac{1}{2}$'},
      studentName: 'Test Student',
      correctAnswers: 50,
      wrongAnswers: 50,
      unanswered: 0,
      score: 37.5,
      totalScore: 100,
      isOnTime: true,
      negativeMarkPerWrong: 0.25,
      rawMarks: 50,
      totalDeduction: 12.5,
    );

    final bytes = await ExamResultPdfService.generatePdfBytes(data);
    expect(bytes.length, greaterThan(1000));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
