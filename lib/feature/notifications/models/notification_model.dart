class NotificationModel {
  final String id;
  final String title;
  final String description;
  final String module;
  final String userId;
  final DateTime time;
  final bool isRead;
  final DateTime createdAt;
  final String? kind;
  final String? campaignId;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.module,
    required this.userId,
    required this.time,
    required this.isRead,
    required this.createdAt,
    this.kind,
    this.campaignId,
  });

  bool get isCustomCampaign => kind == 'custom_campaign';

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final timeRaw = json['time']?.toString();
    final createdRaw = json['createdAt']?.toString();

    final parsedTime = timeRaw != null ? DateTime.tryParse(timeRaw) : null;
    final parsedCreated =
        createdRaw != null ? DateTime.tryParse(createdRaw) : null;
    final fallback = parsedCreated ?? parsedTime ?? DateTime.now();

    return NotificationModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      module: json['module']?.toString() ?? 'general',
      userId: json['userId']?.toString() ?? '',
      time: parsedTime ?? fallback,
      isRead: json['isRead'] == true,
      createdAt: parsedCreated ?? fallback,
      kind: json['kind']?.toString(),
      campaignId: json['campaignId']?.toString(),
    );
  }
}
