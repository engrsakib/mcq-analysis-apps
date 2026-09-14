import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/core/utils/exam_time_utils.dart';

void main() {
  group('ExamTimeUtils', () {
    test('returns Ended when exam window has passed', () {
      final start = DateTime(2026, 1, 1, 10, 0);
      final now = DateTime(2026, 1, 1, 12, 0);

      expect(
        ExamTimeUtils.formatTimeRemaining(start, 60, now: now),
        'Ended',
      );
    });

    test('formats hours and minutes remaining', () {
      final start = DateTime(2026, 1, 1, 10, 0);
      final now = DateTime(2026, 1, 1, 10, 15);

      expect(
        ExamTimeUtils.formatTimeRemaining(start, 90, now: now),
        '1h 15m left',
      );
    });

    test('formats minutes only when under one hour', () {
      final start = DateTime(2026, 1, 1, 10, 0);
      final now = DateTime(2026, 1, 1, 10, 20);

      expect(
        ExamTimeUtils.formatTimeRemaining(start, 60, now: now),
        '40m left',
      );
    });

    test('returns Live now when duration is zero', () {
      final start = DateTime(2026, 1, 1, 10, 0);
      final now = DateTime(2026, 1, 1, 10, 0);

      expect(
        ExamTimeUtils.formatTimeRemaining(start, 0, now: now),
        'Live now',
      );
    });
  });
}
