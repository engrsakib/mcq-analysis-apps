import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/exam/models/exam_model.dart';
import 'package:mcqanalysis/feature/exam/models/question_model.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/exam_result_pdf_data.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/exam_result_pdf_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Bangla-only MCQ exam with negative marking', () async {
    const banglaOptions = ['ক', 'খ', 'গ', 'ঘ'];
    const banglaCorrect = 'ঘ';

    final questions = List.generate(
      30,
      (i) => QuestionModel(
        id: 'q$i',
        questionId: i + 1,
        title: i == 0 ? 'মৌলিক শব্দ কোনটি?' : 'বাংলা প্রশ্ন নম্বর ${i + 1}',
        description: '',
        type: 'general',
        answerType: 'mcq',
        marks: 1,
        options: List.generate(
          4,
          (j) => '${banglaOptions[j]} — উত্তর ${j + 1}',
        ),
        correctAnswer: banglaCorrect,
        blanks: [],
      ),
    );

    final data = ExamResultPdfData(
      exam: ExamModel(
        id: '1',
        examName: 'বাংলা ভাষা ও সাহিত্য পরীক্ষা',
        examNumber: 1,
        examDateTime: DateTime(2026, 1, 1),
        durationMinutes: 60,
        totalMarks: 30,
        negativeMarks: 0.25,
        isStarted: true,
        isCompleted: true,
        isPublished: true,
        questions: questions,
      ),
      answers: {},
      studentName: 'Student Name',
      correctAnswers: 0,
      wrongAnswers: 3,
      unanswered: 27,
      score: 0.25,
      totalScore: 30,
      isOnTime: true,
      rawMarks: 1,
      negativeMarkPerWrong: 0.25,
      totalDeduction: 0.75,
    );

    final bytes = await ExamResultPdfService.generatePdfBytes(data);
    expect(bytes.length, greaterThan(1000));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
