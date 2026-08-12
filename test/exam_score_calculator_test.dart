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

QuestionModel _written({required int questionId}) {
  return QuestionModel(
    id: 'w$questionId',
    questionId: questionId,
    title: 'Written $questionId',
    description: '',
    type: 'general',
    answerType: 'written',
    marks: 5,
    options: const [],
    correctAnswer: null,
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

    test('written answers excluded from score math but counted in correctAnswers',
        () {
      final questions = [
        _mcq(questionId: 1, marks: 1, correctAnswer: 'A'),
        _written(questionId: 2),
      ];
      final answers = {0: 'A', 1: 'My essay answer'};

      final result = ExamScoreCalculator.calculate(
        questions: questions,
        answers: answers,
        negativeMarkPerWrong: 0.25,
        totalScore: 100,
      );

      expect(result.rawMarks, 1);
      expect(result.mcqCorrect, 1);
      expect(result.writtenAnswered, 1);
      expect(result.correctAnswers, 2);
      expect(result.writtenAnswers.length, 1);
      expect(result.finalScore, 1);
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
