class AnnouncementModel {
  final String id;
  final String title;
  final String body;
  final String? link;
  final DateTime? createdAt;
  final bool isRead;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    this.link,
    this.createdAt,
    this.isRead = false,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    final linkRaw = json['link']?.toString().trim();

    return AnnouncementModel(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      link: (linkRaw != null && linkRaw.isNotEmpty) ? linkRaw : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      isRead: json['isRead'] == true,
    );
  }
}
