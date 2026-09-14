class ExamTimeUtils {
  ExamTimeUtils._();

  static String formatTimeRemaining(
    DateTime examStart,
    int durationMinutes, {
    DateTime? now,
  }) {
    if (durationMinutes <= 0) return 'Live now';

    final end = examStart.add(Duration(minutes: durationMinutes));
    final remaining = end.difference(now ?? DateTime.now());

    if (remaining.isNegative || remaining.inSeconds == 0) {
      return 'Ended';
    }

    final hours = remaining.inHours;
    final minutes = remaining.inMinutes.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m left';
    }
    if (minutes > 0) {
      return '${minutes}m left';
    }
    return '${remaining.inSeconds}s left';
  }
}
