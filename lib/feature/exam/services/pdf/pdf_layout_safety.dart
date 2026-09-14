import 'package:pdf/widgets.dart' as pw;

/// Guards against zero-width/zero-height PDF layout assertions.
class PdfLayoutSafety {
  PdfLayoutSafety._();

  static const double minDimension = 1.0;
  static const double minColumnWidth = 100.0;

  static double ensurePositive(double value, {double fallback = minDimension}) {
    if (value.isNaN || value.isInfinite || value <= 0) return fallback;
    return value;
  }

  static double clampWidth(double width, {double min = minDimension, double? max}) {
    var safe = ensurePositive(width, fallback: min);
    if (max != null && safe > max) safe = max;
    return safe;
  }

  static pw.Widget nonZero({
    required pw.Widget child,
    double minWidth = minDimension,
    double minHeight = minDimension,
    double? maxWidth,
    pw.Alignment alignment = pw.Alignment.topLeft,
  }) {
    return pw.Container(
      constraints: maxWidth == null
          ? pw.BoxConstraints(
              minWidth: ensurePositive(minWidth, fallback: minDimension),
              minHeight: ensurePositive(minHeight, fallback: minDimension),
            )
          : pw.BoxConstraints(
              minWidth: ensurePositive(minWidth, fallback: minDimension),
              minHeight: ensurePositive(minHeight, fallback: minDimension),
              maxWidth: maxWidth,
            ),
      alignment: alignment,
      child: child,
    );
  }

  static pw.Widget columnSlot({
    required pw.Widget child,
    required double width,
  }) {
    return pw.SizedBox(
      width: clampWidth(width, min: minColumnWidth),
      child: nonZero(
        child: child,
        minWidth: minColumnWidth,
      ),
    );
  }

  static pw.Widget placeholder({required double width, double height = 1}) {
    return pw.SizedBox(
      width: clampWidth(width, min: minColumnWidth),
      height: ensurePositive(height),
    );
  }
}
