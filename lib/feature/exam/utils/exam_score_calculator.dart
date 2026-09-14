import '../models/question_model.dart';
import 'mcq_answer_utils.dart';

class ExamScoreResult {
  final int totalQuestions;
  final int mcqCorrect;
  final int mcqWrong;
  final int unanswered;
  final double rawMarks;
  final double negativeMarkPerWrong;
  final double totalDeduction;
  final double finalScore;
  final int totalScore;

  const ExamScoreResult({
    required this.totalQuestions,
    required this.mcqCorrect,
    required this.mcqWrong,
    required this.unanswered,
    required this.rawMarks,
    required this.negativeMarkPerWrong,
    required this.totalDeduction,
    required this.finalScore,
    required this.totalScore,
  });

  int get correctAnswers => mcqCorrect;

  int get wrongAnswers => mcqWrong;
}

class ExamScoreCalculator {
  ExamScoreCalculator._();

  static ExamScoreResult calculate({
    required List<QuestionModel> questions,
    required Map<int, dynamic> answers,
    required double negativeMarkPerWrong,
    required int totalScore,
  }) {
    final perWrongDeduction =
        negativeMarkPerWrong.isNaN || negativeMarkPerWrong < 0
            ? 0.0
            : negativeMarkPerWrong;

    var mcqCorrect = 0;
    var mcqWrong = 0;
    var unanswered = 0;
    var rawMarks = 0.0;

    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final answerText = normalizeMcqText(answers[i]?.toString());
      final isAnswered = answerText.isNotEmpty;

      if (!isAnswered) {
        unanswered++;
        continue;
      }

      if (mcqAnswersMatch(answerText, q.correctAnswer)) {
        mcqCorrect++;
        rawMarks += q.marks;
      } else {
        mcqWrong++;
      }
    }

    final totalDeduction = mcqWrong * perWrongDeduction;
    final finalScore =
        (rawMarks - totalDeduction).clamp(0, double.infinity).toDouble();

    return ExamScoreResult(
      totalQuestions: questions.length,
      mcqCorrect: mcqCorrect,
      mcqWrong: mcqWrong,
      unanswered: unanswered,
      rawMarks: rawMarks,
      negativeMarkPerWrong: perWrongDeduction,
      totalDeduction: totalDeduction,
      finalScore: finalScore,
      totalScore: totalScore,
    );
  }

  /// Formats a score for display (e.g. 85, 84.75).
  static String formatScore(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }
}
