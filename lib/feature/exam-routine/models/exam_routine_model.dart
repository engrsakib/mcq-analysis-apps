class ExamRoutineModel {
  final String id;
  final int examRoutineNumber;
  final String title;
  final String description;
  final String status;
  final String thumbnailUrl;
  final String examRoutineUrl;
  final String category;
  final DateTime postDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  ExamRoutineModel({
    required this.id,
    required this.examRoutineNumber,
    required this.title,
    required this.description,
    required this.status,
    required this.thumbnailUrl,
    required this.examRoutineUrl,
    required this.category,
    required this.postDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ExamRoutineModel.fromJson(Map<String, dynamic> json) {
    return ExamRoutineModel(
      id: json['_id'] ?? json['id'] ?? '',
      examRoutineNumber: json['exam_routine_number'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
      examRoutineUrl: json['exam_routine_url'] ?? '',
      category: json['category'] ?? '',
      postDate: DateTime.tryParse(json['post_date'] ?? '') ?? DateTime.now(),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }
}
