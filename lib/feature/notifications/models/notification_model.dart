class NotificationModel {
  final String id;
  final String title;
  final String description;
  final String module;
  final String userId;
  final DateTime time;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.module,
    required this.userId,
    required this.time,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      module: json['module'] as String,
      userId: json['userId'] as String,
      time: DateTime.parse(json['time'] as String),
      isRead: json['isRead'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

}