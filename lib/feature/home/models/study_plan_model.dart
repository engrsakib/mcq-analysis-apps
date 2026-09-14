class StudyPlanModel {
  final String id;
  final int studyPlanNumber;
  final String title;
  final String description;
  final String status;
  final String thumbnailUrl;
  final String studyPlanUrl;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;

  StudyPlanModel({
    required this.id,
    required this.studyPlanNumber,
    required this.title,
    required this.description,
    required this.status,
    required this.thumbnailUrl,
    required this.studyPlanUrl,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StudyPlanModel.fromJson(Map<String, dynamic> json) {
    return StudyPlanModel(
      id: json['_id'] ?? json['id'] ?? '',
      studyPlanNumber: json['study_plan_number'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
      studyPlanUrl: json['study_plan_url'] ?? '',
      category: json['category'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'study_plan_number': studyPlanNumber,
      'title': title,
      'description': description,
      'status': status,
      'thumbnail_url': thumbnailUrl,
      'study_plan_url': studyPlanUrl,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}