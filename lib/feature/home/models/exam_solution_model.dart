class ExamSolutionModel {
  final String id;
  final int examSolutionNumber;
  final String title;
  final String description;
  final String status;
  final String examSolutionUrl;
  final String thumbnailUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  ExamSolutionModel({
    required this.id,
    required this.examSolutionNumber,
    required this.title,
    required this.description,
    required this.status,
    required this.examSolutionUrl,
    required this.thumbnailUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ExamSolutionModel.fromJson(Map<String, dynamic> json) {
    return ExamSolutionModel(
      id: json['_id'] ?? json['id'] ?? '',
      examSolutionNumber: json['exam_solution_number'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      examSolutionUrl: json['exam_solution_url'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'exam_solution_number': examSolutionNumber,
      'title': title,
      'description': description,
      'status': status,
      'exam_solution_url': examSolutionUrl,
      'thumbnail_url': thumbnailUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
