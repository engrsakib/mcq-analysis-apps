import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/dashboard/models/performance_models.dart';

void main() {
  test('parses empty performance response as an empty report', () {
    final report = PerformanceReport.fromJson({'data': {}});

    expect(report.summary.totalAttempts, 0);
    expect(report.subjects, isEmpty);
    expect(report.attempts, isEmpty);
  });

  test('keeps unanswered status and submitted answer review fields', () {
    final report = PerformanceReport.fromJson({
      'summary': {'totalAttempts': 8, 'unanswered': 1},
      'subjects': [
        {
          'subject': 'Bangla',
          'correct': 2,
          'wrong': 1,
          'unanswered': 1,
          'topics': [],
        },
      ],
      'attempts': [
        {
          'exam_number': 1001,
          'score': 6,
          'attemptAnswers': [
            {
              'question': 'Question 1',
              'subject': 'Bangla',
              'topicName': 'Grammar',
              'status': 'unanswered',
              'submittedAnswer': null,
              'correctAnswer': '2',
            },
          ],
        },
      ],
    });

    expect(report.summary.totalAttempts, 8);
    expect(report.subjects.single.unanswered, 1);
    expect(report.attempts.single.answers.single.unanswered, isTrue);
    expect(report.attempts.single.answers.single.correctAnswer, '2');
  });

  test('accepts legacy performance and answer-review field names', () {
    final report = PerformanceReport.fromJson({
      'summary': {'attempts': 1, 'correctAnswers': 1},
      'subjectPerformance': [
        {'subject': 'English', 'correctAnswers': 1},
      ],
      'examAttempts': [
        {
          'examName': 'Legacy exam',
          'answerDetails': [
            {
              'questionText': 'Legacy question',
              'subject': 'English',
              'topicName': 'Grammar',
              'selectedAnswer': 'A',
              'status': 'correct',
            },
          ],
        },
      ],
    });

    expect(report.summary.totalAttempts, 1);
    expect(report.subjects.single.name, 'English');
    expect(report.attempts.single.answers.single.question, 'Legacy question');
  });
}
