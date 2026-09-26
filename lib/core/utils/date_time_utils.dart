import 'package:intl/intl.dart';

/// Bangladesh Standard Time helpers (UTC+6, no DST).
class DateTimeUtils {
  static const Duration _bstOffset = Duration(hours: 6);

  /// Converts any [dateTime] to Bangladesh Standard Time (UTC+6).
  static DateTime toBangladeshTime(DateTime dateTime) {
    return dateTime.toUtc().add(_bstOffset);
  }

  static String formatDate(
    DateTime dateTime, {
    String pattern = 'dd MMM yyyy',
  }) {
    return DateFormat(pattern).format(toBangladeshTime(dateTime));
  }

  static String formatTime(
    DateTime dateTime, {
    String pattern = 'hh:mm a',
  }) {
    return DateFormat(pattern).format(toBangladeshTime(dateTime));
  }

  static String formatDateTime(
    DateTime dateTime, {
    String pattern = 'dd MMMM, hh:mm a',
  }) {
    return DateFormat(pattern).format(toBangladeshTime(dateTime));
  }

  static const List<String> _englishMonthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// e.g. `24 Sep` (English 3-letter month, BST, date only).
  static String formatExamScheduleShort(DateTime dateTime) {
    final bst = toBangladeshTime(dateTime);
    final day = bst.day.toString().padLeft(2, '0');
    final month = _englishMonthsShort[bst.month - 1];
    return '$day $month';
  }

  /// Formats exam countdown seconds as `MM:SS` or `HH:MM:SS`.
  static String formatCountdown(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}
