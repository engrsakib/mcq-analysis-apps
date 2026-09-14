import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/search/models/global_search_response.dart';

void main() {
  group('GlobalSearchResponse', () {
    test('parses grouped search response from API shape', () {
      final json = {
        'query': 'database',
        'results': {
          'exams': {
            'data': [
              {
                '_id': '665f1a2b3c4d5e6f7a8b9c0d',
                'exam_number': 1234567890123,
                'exam_name': 'BCS Preliminary Mock Test',
                'exam_date_time': '2026-07-15T10:00:00.000Z',
                'isSubmitted': false,
                'is_completed': false,
                'is_started': true,
              },
            ],
            'meta': {
              'page': 1,
              'limit': 10,
              'total': 1,
              'totalPage': 1,
            },
          },
          'books': {
            'data': [
              {
                '_id': 'book1',
                'book_number': 101,
                'is_published': true,
                '__v': 0,
                'title': 'Database Book',
                'description': 'Intro to DB',
                'thumbnail_url': 'https://example.com/book.jpg',
                'price': 500,
                'buy_url': 'https://example.com/buy',
              },
            ],
            'meta': {
              'page': 1,
              'limit': 10,
              'total': 1,
              'totalPage': 1,
            },
          },
          'youtube': {
            'data': [
              {
                '_id': 'vid1',
                'video_number': 1,
                'is_published': true,
                '__v': 0,
                'title': 'Database Tutorial',
                'description': 'Learn DB',
                'video_url': 'https://youtube.com/watch?v=abc',
                'thumbnail_url': 'https://example.com/vid.jpg',
              },
            ],
            'meta': {
              'page': 1,
              'limit': 10,
              'total': 1,
              'totalPage': 1,
            },
          },
          'studyPlans': {
            'data': [
              {
                '_id': 'plan1',
                'study_plan_number': 1,
                'title': 'Database Study Plan',
                'description': 'Plan desc',
                'status': 'active',
                'thumbnail_url': 'https://example.com/plan.jpg',
                'study_plan_url': 'https://example.com/plan',
                'category': 'CS',
                'createdAt': '2026-01-01T00:00:00.000Z',
                'updatedAt': '2026-01-02T00:00:00.000Z',
              },
            ],
            'meta': {
              'page': 1,
              'limit': 10,
              'total': 1,
              'totalPage': 1,
            },
          },
          'guidelines': {
            'data': [
              {
                '_id': 'guide1',
                'guideline_number': 1,
                'title': 'Database Guidelines',
                'category': 'Prep',
                'description': '<p>Guide content</p>',
                'status': 'active',
                'thumbnail_url': 'https://example.com/guide.jpg',
                '__v': 0,
              },
            ],
            'meta': {
              'page': 1,
              'limit': 10,
              'total': 1,
              'totalPage': 1,
            },
          },
        },
      };

      final response = GlobalSearchResponse.fromJson(json);

      expect(response.query, 'database');
      expect(response.exams.data.length, 1);
      expect(response.exams.data.first.examName, 'BCS Preliminary Mock Test');
      expect(response.exams.meta.total, 1);
      expect(response.exams.meta.hasMore, isFalse);

      expect(response.books.data.length, 1);
      expect(response.books.data.first.title, 'Database Book');

      expect(response.youtube.data.length, 1);
      expect(response.youtube.data.first.title, 'Database Tutorial');

      expect(response.studyPlans.data.length, 1);
      expect(response.studyPlans.data.first.id, 'plan1');
      expect(response.studyPlans.data.first.title, 'Database Study Plan');

      expect(response.guidelines.data.length, 1);
      expect(response.guidelines.data.first.title, 'Database Guidelines');
    });

    test('SearchPaginationMeta.hasMore is true when page < totalPage', () {
      const meta = SearchPaginationMeta(
        page: 1,
        limit: 10,
        total: 25,
        totalPage: 3,
      );

      expect(meta.hasMore, isTrue);
    });

    test('SearchPaginationMeta.hasMore is false on last page', () {
      const meta = SearchPaginationMeta(
        page: 3,
        limit: 10,
        total: 25,
        totalPage: 3,
      );

      expect(meta.hasMore, isFalse);
    });
  });
}
