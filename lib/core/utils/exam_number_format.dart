class ExamNumberFormat {
  ExamNumberFormat._();

  static const int _maxShortId = 9999;

  /// Display as 0001–9999 for sequential IDs; legacy EAN IDs unchanged.
  static String format(int? examNumber) {
    if (examNumber == null) {
      return 'N/A';
    }
    if (examNumber >= 1 && examNumber <= _maxShortId) {
      return examNumber.toString().padLeft(4, '0');
    }
    return examNumber.toString();
  }

  static String withHash(int? examNumber) {
    if (examNumber == null) {
      return '#N/A';
    }
    return '#${format(examNumber)}';
  }
}
