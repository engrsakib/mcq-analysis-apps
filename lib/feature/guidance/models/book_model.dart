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
          id: json['_id'],
          bookNumber: json['book_number'],
          isPublished: json['is_published'],
          version: json['__v'],
          title: json['title'],
          description: json['description'],
          thumbnailUrl: json['thumbnail_url'],
          price: json['price'],
          shopUrl: json['buy_url'],
        );
      }
    }