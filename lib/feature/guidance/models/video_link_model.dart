class VideoLinkModel{

  String id;
  int number;
  bool isPublished;
  int version;
  String title;
  String description;
  String url;
  String thambnailUrl;

  VideoLinkModel({
    required this.title,
    required this.description,
    required this.url,
    required this.thambnailUrl,
    required this.id,
    required this.number,
    required this.isPublished,
    required this.version,
  });

  factory VideoLinkModel.fromJson(Map<String, dynamic> json) {
    return VideoLinkModel(
      title: json['title'],
      description: json['description'],
      url: json['video_url'],
      thambnailUrl: json['thumbnail_url'],
      id: json['_id'],
      number: json['video_number'],
      isPublished: json['is_published'],
      version: json['__v'],
    );
  }

}