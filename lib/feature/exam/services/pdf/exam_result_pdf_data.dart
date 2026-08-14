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
  final double score;
  final int totalScore;
  final bool isOnTime;
  final double rawMarks;
  final double negativeMarkPerWrong;
  final double totalDeduction;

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
    double? rawMarks,
    this.negativeMarkPerWrong = 0,
    this.totalDeduction = 0,
  }) : rawMarks = rawMarks ?? score;

  double get percentage =>
      totalScore > 0 ? (score / totalScore * 100) : 0.0;

  bool get hasNegativeMarking => negativeMarkPerWrong > 0;
}
