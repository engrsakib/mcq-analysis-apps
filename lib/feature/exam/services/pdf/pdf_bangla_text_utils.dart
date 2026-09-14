import '../../../../core/utils/math_content_utils.dart';

/// Bangla text helpers for PDF export.
class PdfBanglaTextUtils {
  PdfBanglaTextUtils._();

  static final RegExp _complexBanglaPattern = RegExp(
    r'[\u0980-\u09FF]*[\u09CD][\u0980-\u09FF]|'
    r'[\u0980-\u09FF][\u09BE-\u09CC]|'
    r'[\u09BE-\u09CC][\u0980-\u09FF]',
  );

  /// True when text should be rendered as a Flutter widget screenshot.
  ///
  /// All Bangla strings use image capture because the pdf package cannot shape
  /// Indic conjuncts reliably.
  static bool needsImageCapture(String text) =>
      MathContentUtils.containsBangla(text);

  /// True for strings with conjuncts / matras that break in pw.Text.
  static bool hasComplexShaping(String text) =>
      MathContentUtils.containsBangla(text) && _complexBanglaPattern.hasMatch(text);

  /// Legacy preprocessing kept as last-resort fallback for pw.Text paths.
  static String prepareForPdf(String input) {
    if (input.isEmpty || !MathContentUtils.containsBangla(input)) {
      return input;
    }
    return input;
  }
}
