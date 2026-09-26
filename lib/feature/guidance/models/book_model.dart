class BookModel {
  String id;
  int bookNumber;
  bool isPublished;
  int version;
  String title;
  String description;
  String thumbnailUrl;
  int price;
  String shopUrl;

  BookModel({
    required this.id,
    required this.bookNumber,
    required this.isPublished,
    required this.version,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.price,
    required this.shopUrl,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: _readString(json['_id'] ?? json['id']),
      bookNumber: _readInt(json['book_number']),
      isPublished: json['is_published'] == true,
      version: _readInt(json['__v']),
      title: _readString(json['title']),
      description: _readString(json['description']),
      thumbnailUrl: _readString(
        json['thumbnail_url'] ?? json['thumbnailUrl'] ?? json['thumbnail'],
      ),
      price: _readInt(json['price']),
      shopUrl: _readString(json['buy_url'] ?? json['shop_url']),
    );
  }

  static String _readString(dynamic value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  static int _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
