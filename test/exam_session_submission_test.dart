import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/exam/session/exam_session.dart';

void main() {
  test('offline session round-trips Flutter text and unanswered values', () {
    final session = ExamSession(
      examNumber: 42,
      startedAt: '2026-01-01T00:00:00Z',
      deadlineAt: '2026-01-01T01:00:00Z',
      windowEndAt: '2026-01-01T02:00:00Z',
      answers: {'1': 'Answer text', '2': null},
    );

    final restored = ExamSession.fromJson(session.toJson());

    expect(restored.answers['1'], 'Answer text');
    expect(restored.answers['2'], isNull);
  });
}
