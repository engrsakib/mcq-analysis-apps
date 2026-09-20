import '../models/exam_model.dart';

class ExamSessionTiming {
  ExamSessionTiming._();

  static DateTime windowEndAt(ExamModel exam) {
    return exam.examDateTime
        .toUtc()
        .add(Duration(minutes: exam.durationMinutes));
  }

  static DateTime personalDeadlineAt(DateTime startedAt, ExamModel exam) {
    return startedAt.toUtc().add(Duration(minutes: exam.durationMinutes));
  }

  static bool isWithinOfficialWindow(DateTime instant, ExamModel exam) {
    final start = exam.examDateTime.toUtc();
    final end = windowEndAt(exam);
    return !instant.isBefore(start) && !instant.isAfter(end);
  }

  /// During the live window: min(personal, window end). After window: personal only (late attempt).
  static DateTime effectiveDeadlineAt({
    required DateTime startedAt,
    required DateTime now,
    required ExamModel exam,
  }) {
    final personal = personalDeadlineAt(startedAt, exam);
    final windowEnd = windowEndAt(exam);

    if (now.isAfter(windowEnd) || startedAt.isAfter(windowEnd)) {
      return personal;
    }

    return personal.isBefore(windowEnd) ? personal : windowEnd;
  }

  static int effectiveRemainingSeconds({
    required DateTime now,
    required DateTime startedAt,
    required ExamModel exam,
  }) {
    final end = effectiveDeadlineAt(
      startedAt: startedAt,
      now: now,
      exam: exam,
    );
    final seconds = end.difference(now.toUtc()).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  static bool isOnTimeAt({
    required DateTime submitAt,
    required DateTime startedAt,
    required ExamModel exam,
  }) {
    if (!isWithinOfficialWindow(submitAt.toUtc(), exam)) {
      return false;
    }

    final windowEnd = windowEndAt(exam);
    final personal = personalDeadlineAt(startedAt, exam);
    final deadline = personal.isBefore(windowEnd) ? personal : windowEnd;
    return !submitAt.toUtc().isAfter(deadline);
  }

  static bool isLateAttempt({
    required DateTime now,
    required ExamModel exam,
  }) {
    return !isWithinOfficialWindow(now.toUtc(), exam);
  }

  /// Countdown shown in the app bar: tied to exam start/end, not when the user joined.
  static int officialWindowRemainingSeconds({
    required DateTime now,
    required ExamModel exam,
  }) {
    final start = exam.examDateTime.toUtc();
    final end = windowEndAt(exam);
    final nowUtc = now.toUtc();

    if (nowUtc.isBefore(start)) {
      return exam.durationMinutes * 60;
    }

    final seconds = end.difference(nowUtc).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  static bool isPracticePhase({
    required DateTime now,
    required ExamModel exam,
  }) {
    return now.toUtc().isAfter(windowEndAt(exam));
  }
}
