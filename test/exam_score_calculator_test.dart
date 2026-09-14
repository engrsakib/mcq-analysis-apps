import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/exam/models/question_model.dart';
import 'package:mcqanalysis/feature/exam/utils/exam_score_calculator.dart';

QuestionModel _mcq({
  required int questionId,
  required int marks,
  required String correctAnswer,
  List<String>? options,
}) {
  final opts = options ?? [correctAnswer, 'Wrong A', 'Wrong B', 'Wrong C'];
  return QuestionModel(
    id: 'q$questionId',
    questionId: questionId,
    title: 'Question $questionId',
    description: '',
    type: 'general',
    answerType: 'mcq',
    marks: marks,
    options: opts,
    correctAnswer: correctAnswer,
    blanks: const [],
  );
}

void main() {
  group('ExamScoreCalculator', () {
    test('zero negative mark: finalScore equals rawMarks', () {
      final questions = [
        _mcq(questionId: 1, marks: 1, correctAnswer: 'A'),
        _mcq(questionId: 2, marks: 1, correctAnswer: 'B'),
        _mcq(questionId: 3, marks: 1, correctAnswer: 'C'),
      ];
      final answers = {0: 'A', 1: 'X', 2: 'C'};

      final result = ExamScoreCalculator.calculate(
        questions: questions,
        answers: answers,
        negativeMarkPerWrong: 0,
        totalScore: 100,
      );

      expect(result.rawMarks, 2);
      expect(result.totalDeduction, 0);
      expect(result.finalScore, 2);
      expect(result.mcqCorrect, 2);
      expect(result.mcqWrong, 1);
    });

    test('4 wrong × 0.25 deduction = 1.0', () {
      final questions = List.generate(
        10,
        (i) => _mcq(
          questionId: i,
          marks: 1,
          correctAnswer: 'Correct',
        ),
      );
      final answers = <int, dynamic>{
        for (var i = 0; i < 6; i++) i: 'Correct',
        for (var i = 6; i < 10; i++) i: 'Wrong',
      };

      final result = ExamScoreCalculator.calculate(
        questions: questions,
        answers: answers,
        negativeMarkPerWrong: 0.25,
        totalScore: 100,
      );

      expect(result.rawMarks, 6);
      expect(result.mcqWrong, 4);
      expect(result.totalDeduction, 1.0);
      expect(result.finalScore, 5.0);
    });

    test('deduction greater than raw marks floors finalScore at 0', () {
      final questions = [
        _mcq(questionId: 1, marks: 1, correctAnswer: 'A'),
        _mcq(questionId: 2, marks: 1, correctAnswer: 'B'),
        _mcq(questionId: 3, marks: 1, correctAnswer: 'C'),
      ];
      final answers = {0: 'A', 1: 'X', 2: 'Y'};

      final result = ExamScoreCalculator.calculate(
        questions: questions,
        answers: answers,
        negativeMarkPerWrong: 1.0,
        totalScore: 100,
      );

      expect(result.rawMarks, 1);
      expect(result.totalDeduction, 2);
      expect(result.finalScore, 0);
    });

    test('unanswered questions incur no deduction', () {
      final questions = [
        _mcq(questionId: 1, marks: 1, correctAnswer: 'A'),
        _mcq(questionId: 2, marks: 1, correctAnswer: 'B'),
        _mcq(questionId: 3, marks: 1, correctAnswer: 'C'),
      ];
      final answers = {0: 'A'};

      final result = ExamScoreCalculator.calculate(
        questions: questions,
        answers: answers,
        negativeMarkPerWrong: 0.25,
        totalScore: 100,
      );

      expect(result.mcqWrong, 0);
      expect(result.unanswered, 2);
      expect(result.totalDeduction, 0);
      expect(result.finalScore, 1);
    });

    test('variable MCQ marks sum correctly for rawMarks', () {
      final questions = [
        _mcq(questionId: 1, marks: 2, correctAnswer: 'A'),
        _mcq(questionId: 2, marks: 3, correctAnswer: 'B'),
        _mcq(questionId: 3, marks: 5, correctAnswer: 'C'),
      ];
      final answers = {0: 'A', 1: 'B', 2: 'Wrong'};

      final result = ExamScoreCalculator.calculate(
        questions: questions,
        answers: answers,
        negativeMarkPerWrong: 0.25,
        totalScore: 100,
      );

      expect(result.rawMarks, 5); // 2 + 3
      expect(result.mcqWrong, 1);
      expect(result.totalDeduction, 0.25);
      expect(result.finalScore, 4.75);
    });

    test('correctAnswers and wrongAnswers match MCQ counts only', () {
      final questions = [
        _mcq(questionId: 1, marks: 1, correctAnswer: 'A'),
        _mcq(questionId: 2, marks: 1, correctAnswer: 'B'),
        _mcq(questionId: 3, marks: 1, correctAnswer: 'C'),
      ];
      final answers = {0: 'A', 1: 'X', 2: 'C'};

      final result = ExamScoreCalculator.calculate(
        questions: questions,
        answers: answers,
        negativeMarkPerWrong: 0.25,
        totalScore: 100,
      );

      expect(result.correctAnswers, 2);
      expect(result.wrongAnswers, 1);
      expect(result.mcqCorrect, result.correctAnswers);
      expect(result.mcqWrong, result.wrongAnswers);
      expect(result.correctAnswers + result.wrongAnswers + result.unanswered,
          result.totalQuestions);
    });

    test('trailing spaces in options do not mark correct answers as wrong', () {
      final questions = [
        _mcq(
          questionId: 1,
          marks: 1,
          correctAnswer: 'Option A',
          options: const ['Option A ', 'Option B', 'Option C', 'Option D'],
        ),
        _mcq(
          questionId: 2,
          marks: 1,
          correctAnswer: 'Option B',
          options: const ['Option A', 'Option B ', 'Option C', 'Option D'],
        ),
      ];
      final answers = {0: 'Option A ', 1: 'Option B '};

      final result = ExamScoreCalculator.calculate(
        questions: questions,
        answers: answers,
        negativeMarkPerWrong: 0.25,
        totalScore: 9,
      );

      expect(result.correctAnswers, 2);
      expect(result.wrongAnswers, 0);
      expect(result.finalScore, 2);
    });

    test('QuestionModel.fromJson trims option trailing spaces from API payload', () {
      final question = QuestionModel.fromJson({
        '_id': '6a7f39c3fd83c37bfbd95b7e',
        'questionId': 9004313603942,
        'title': 'সম্বোধন পদে কোন যদি চিহ্ন বসে?',
        'type': 'general',
        'options': [],
        'answerType': 'mcq',
        'marks': 1,
        'answer': {
          'options': ['কমা ', 'ড্যাস', 'সেমিকোলন', 'হাইফেন'],
          'correctAnswer': '1',
        },
        'blanks': [],
      });

      expect(question.correctAnswer, 'কমা');
      expect(question.options.first, 'কমা');

      final result = ExamScoreCalculator.calculate(
        questions: [question],
        answers: {0: 'কমা '},
        negativeMarkPerWrong: 0.25,
        totalScore: 1,
      );

      expect(result.correctAnswers, 1);
      expect(result.wrongAnswers, 0);
    });

    test('negative negativeMarkPerWrong treated as zero', () {
      final questions = [
        _mcq(questionId: 1, marks: 1, correctAnswer: 'A'),
      ];
      final answers = {0: 'Wrong'};

      final result = ExamScoreCalculator.calculate(
        questions: questions,
        answers: answers,
        negativeMarkPerWrong: -0.25,
        totalScore: 100,
      );

      expect(result.negativeMarkPerWrong, 0);
      expect(result.totalDeduction, 0);
      expect(result.finalScore, 0);
    });
  });

  group('ExamScoreCalculator.formatScore', () {
    test('trims trailing zeros for whole numbers', () {
      expect(ExamScoreCalculator.formatScore(85), '85');
      expect(ExamScoreCalculator.formatScore(85.0), '85');
    });

    test('shows two decimals when needed', () {
      expect(ExamScoreCalculator.formatScore(84.75), '84.75');
    });
  });
}
