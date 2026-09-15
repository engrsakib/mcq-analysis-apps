import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/exam/models/question_model.dart';
import 'package:mcqanalysis/feature/exam/utils/mcq_answer_utils.dart';

void main() {
  group('parseMcqOption', () {
    test('plain text', () {
      final content = parseMcqOption('CPU');
      expect(content.text, 'CPU');
      expect(content.hasImage, isFalse);
    });

    test('plain image url', () {
      const url = 'https://res.cloudinary.com/demo/image/upload/v1/a.png';
      final content = parseMcqOption(url);
      expect(content.imageUrl, url);
      expect(content.hasText, isFalse);
    });

    test('json string with text and image', () {
      const raw =
          '{"text":"Label","image_url":"https://res.cloudinary.com/demo/x.jpg"}';
      final content = parseMcqOption(raw);
      expect(content.text, 'Label');
      expect(content.imageUrl, contains('cloudinary.com'));
      expect(content.hasImage, isTrue);
      expect(content.hasText, isTrue);
    });

    test('map from API', () {
      final content = parseMcqOption({
        'text': 'RAM',
        'image_url': 'https://res.cloudinary.com/demo/r.png',
      });
      expect(content.text, 'RAM');
      expect(content.hasImage, isTrue);
    });
  });

  group('QuestionModel.fromJson options', () {
    test('maps object options to json-encoded strings', () {
      final question = QuestionModel.fromJson({
        '_id': 'abc',
        'questionId': 1,
        'title': 'ICT',
        'type': 'ict',
        'answerType': 'mcq',
        'marks': 1,
        'image_url': 'https://res.cloudinary.com/demo/q.png',
        'answer': {
          'options': [
            {'text': 'A', 'image_url': 'https://res.cloudinary.com/demo/a.png'},
            'Plain',
          ],
          'correctAnswer': '1',
        },
        'blanks': [],
      });

      expect(question.imageUrl, contains('cloudinary.com'));
      expect(question.options.length, 2);
      expect(parseMcqOption(question.options[0]).hasImage, isTrue);
      expect(parseMcqOption(question.options[0]).text, 'A');
      expect(question.options[1], 'Plain');
      expect(question.correctAnswer, question.options[0]);
    });
  });
}
