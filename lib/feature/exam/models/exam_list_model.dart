class ExamListModel {
  final String id;
  final int examNumber;
  final String examName;
  final DateTime examDateTime;
  final bool isCompleted;
  final bool isSubmitted;
  final bool is_Started;

  ExamListModel({
    required this.id,
    required this.examNumber,
    required this.examName,
    required this.examDateTime,
    required this.isCompleted,
    required this.isSubmitted,
    required this.is_Started,
  });

  factory ExamListModel.fromJson(Map<String, dynamic> json) {
    return ExamListModel(
      id: json['_id'] ?? '',
      examNumber: json['exam_number'] ?? 0,
      examName: json['exam_name'] ?? '',
      examDateTime: DateTime.parse(json['exam_date_time']),
      isCompleted: json['is_completed'] ?? false,
      isSubmitted: json['isSubmitted'] ?? false,
      is_Started: json['is_started'] ?? false
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'exam_number': examNumber,
      'exam_name': examName,
      'exam_date_time': examDateTime.toIso8601String(),
      'is_completed': isCompleted,
      'isSubmitted': isSubmitted,
      'is_started': is_Started
    };
  }
}