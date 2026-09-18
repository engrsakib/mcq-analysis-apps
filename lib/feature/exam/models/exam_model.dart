import 'package:mcqanalysis/feature/exam/models/question_model.dart';

class ExamModel {
  final String id;
  final int examNumber;
  final String examName;
  final DateTime examDateTime;
  final int durationMinutes;
  final int totalMarks;
  final double negativeMarks;
  final bool isStarted;
  final bool isCompleted;
  final bool isPublished;
  final List<QuestionModel> questions;

  ExamModel({
    required this.id,
    required this.examNumber,
    required this.examName,
    required this.examDateTime,
    required this.durationMinutes,
    required this.totalMarks,
    required this.negativeMarks,
    required this.isStarted,
    required this.isCompleted,
    required this.isPublished,
    required this.questions,
  });

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: json['_id'],
      examNumber: json['exam_number'],
      examName: json['exam_name'],
      examDateTime: DateTime.parse(json['exam_date_time'].toString()).toUtc(),
      durationMinutes: json['duration_minutes'],
      totalMarks: json['total_marks'],
      negativeMarks: (json['negative_mark'] ?? 0).toDouble(),
      isStarted: json['is_started'] ?? false,
      isCompleted: json['is_completed'] ?? false,
      isPublished: json['is_published'] ?? false,
      questions: (json['questions'] as List)
          .map((e) => QuestionModel.fromJson(e))
          .toList(),
    );
  }
}