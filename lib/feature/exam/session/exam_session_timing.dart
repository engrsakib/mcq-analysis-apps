import '../models/exam_model.dart';

class ExamSessionTiming {
  ExamSessionTiming._();

  static DateTime windowEndAt(ExamModel exam) {
    return exam.examDateTime.add(Duration(minutes: exam.durationMinutes));
  }

  static DateTime personalDeadlineAt(DateTime startedAt, ExamModel exam) {
    return startedAt.add(Duration(minutes: exam.durationMinutes));
  }

  static DateTime effectiveDeadlineAt({
    required DateTime startedAt,
    required ExamModel exam,
  }) {
    final personal = personalDeadlineAt(startedAt, exam);
    final windowEnd = windowEndAt(exam);
    return personal.isBefore(windowEnd) ? personal : windowEnd;
  }

  static int effectiveRemainingSeconds({
    required DateTime now,
    required DateTime startedAt,
    required ExamModel exam,
  }) {
    final end = effectiveDeadlineAt(startedAt: startedAt, exam: exam);
    final seconds = end.difference(now).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  static bool isOnTimeAt({
    required DateTime submitAt,
    required DateTime startedAt,
    required ExamModel exam,
  }) {
    final deadline = effectiveDeadlineAt(startedAt: startedAt, exam: exam);
    return !submitAt.isAfter(deadline);
  }
}
