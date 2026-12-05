class ExamListModel {
  final String id;
  final int examNumber;
  final String examName;
  final String subject;
  final DateTime examDateTime;
  final bool isCompleted;
  final bool isSubmitted;
  final bool is_Started;
  final bool isPracticeMode;
  final bool isLive;
  final int durationMinutes;
  final int totalMarks;
  final String? examTypeId;
  final String? examTypeName;

  ExamListModel({
    required this.id,
    required this.examNumber,
    required this.examName,
    required this.subject,
    required this.examDateTime,
    required this.isCompleted,
    required this.isSubmitted,
    required this.is_Started,
    required this.isPracticeMode,
    required this.isLive,
    required this.durationMinutes,
    required this.totalMarks,
    this.examTypeId,
    this.examTypeName,
  });

  /// Practice exams stay actionable after completion so users can retake them.
  bool get canRetakeInPracticeMode => isPracticeMode && is_Started;

  /// Whether the start/action button should be tappable.
  /// Completed exams stay open for late / practice attempts (is_on_time: false).
  bool get isActionEnabled => is_Started;

  bool get isCurrentlyLive =>
      isLive || (is_Started && !isCompleted && !isSubmitted);

  bool get isModelTest =>
      subject.trim().isEmpty || subject.trim() == 'Model Test';

  bool get isSubjectiveExam => !isModelTest;

  bool get isPreviousExam =>
      isModelTest && (isCompleted || isSubmitted);

  factory ExamListModel.fromJson(Map<String, dynamic> json) {
    return ExamListModel(
      id: json['_id'] ?? '',
      examNumber: json['exam_number'] ?? 0,
      examName: json['exam_name'] ?? '',
      subject: json['subject'] ?? 'Model Test',
      examDateTime: DateTime.parse(json['exam_date_time']),
      isCompleted: json['is_completed'] ?? false,
      isSubmitted: json['isSubmitted'] ?? false,
      is_Started: json['is_started'] ?? false,
      isPracticeMode: json['is_practice_mode'] ?? json['isPractice'] ?? false,
      isLive: json['isLive'] ?? json['is_live'] ?? false,
      durationMinutes: json['duration_minutes'] ?? 0,
      totalMarks: json['total_marks'] ?? 0,
      examTypeId: (json['exam_type']?['id'] ?? json['exam_type']?['_id'] ?? json['exam_type_id']?['_id'])?.toString(),
      examTypeName: json['exam_type']?['name']?.toString() ?? json['exam_type_id']?['name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'exam_number': examNumber,
      'exam_name': examName,
      'subject': subject,
      'exam_date_time': examDateTime.toIso8601String(),
      'is_completed': isCompleted,
      'isSubmitted': isSubmitted,
      'is_started': is_Started,
      'is_practice_mode': isPracticeMode,
      'isLive': isLive,
      'duration_minutes': durationMinutes,
      'total_marks': totalMarks,
    };
  }
}
