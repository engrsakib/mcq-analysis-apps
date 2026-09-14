class GuidelineModel {
        String id;
        int guidelineNumber;
        String title;
        String category;
        String description;
        String status;
        String thumbnailUrl;
        int version;

        GuidelineModel({
          required this.id,
          required this.guidelineNumber,
          required this.title,
          required this.category,
          required this.description,
          required this.status,
          required this.thumbnailUrl,
          required this.version,
        });

        factory GuidelineModel.fromJson(Map<String, dynamic> json) {
          return GuidelineModel(
            id: json['_id'],
            guidelineNumber: json['guideline_number'],
            title: json['title'],
            category: json['category'],
            description: json['description'],
            status: json['status'],
            thumbnailUrl: json['thumbnail_url'],
            version: json['__v'],
          );
        }
      }