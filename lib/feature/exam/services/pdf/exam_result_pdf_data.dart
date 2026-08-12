import '../../models/exam_model.dart';

/// Data required to build an exam result PDF.
class ExamResultPdfData {
  final ExamModel exam;
  final Map<int, dynamic> answers;
  final String studentName;
  final String? studentPhone;
  final int correctAnswers;
  final int wrongAnswers;
  final int unanswered;
  final int score;
  final int totalScore;
  final bool isOnTime;

  const ExamResultPdfData({
    required this.exam,
    required this.answers,
    required this.studentName,
    this.studentPhone,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.unanswered,
    required this.score,
    required this.totalScore,
    required this.isOnTime,
  });

  double get percentage =>
      totalScore > 0 ? (score / totalScore * 100) : 0.0;
}
