import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/guidance/models/book_model.dart';

void main() {
  group('BookModel.fromJson', () {
    test('reads https thumbnail_url from the books API', () {
      final book = BookModel.fromJson({
        '_id': 'book1',
        'book_number': 9006961034291,
        'is_published': true,
        '__v': 0,
        'title': 'Viva Analysis',
        'description': ' ',
        'thumbnail_url':
            'https://res.cloudinary.com/do0mrgzng/image/upload/v1790083292/2403772.jpg',
        'price': 257,
        'buy_url': 'https://rkmri.co/example',
      });

      expect(book.title, 'Viva Analysis');
      expect(book.thumbnailUrl, contains('res.cloudinary.com'));
      expect(book.bookNumber, 9006961034291);
    });

    test('keeps data-uri thumbnails so the UI can decode them', () {
      final book = BookModel.fromJson({
        'id': 'book2',
        'title': 'Legacy cover',
        'thumbnail_url': 'data:image/jpeg;base64,/9j/4AAQ',
        'price': 100,
        'buy_url': 'https://example.com',
      });

      expect(book.thumbnailUrl.startsWith('data:image/jpeg;base64,'), isTrue);
    });

    test('falls back to empty string when thumbnail is missing', () {
      final book = BookModel.fromJson({
        'title': 'No cover',
        'price': 10,
      });

      expect(book.thumbnailUrl, isEmpty);
      expect(book.id, isEmpty);
    });
  });
}
