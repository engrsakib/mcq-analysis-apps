import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Loads and caches SolaimanLipi for PDF export.
///
/// All PDF text must use [bangla] as the primary font. Helvetica is only
/// registered as [fontFallback] for missing glyphs — never as primary on
/// mixed Bangla/English lines.
class PdfFontRegistry {
  PdfFontRegistry._(this.bangla, this._fallback);

  final pw.Font bangla;
  final pw.Font _fallback;

  static const primaryAsset = 'assets/fonts/SolaimanLipi.ttf';

  static PdfFontRegistry? _cache;

  static Future<PdfFontRegistry> load() async {
    if (_cache != null) return _cache!;

    final bytes = await rootBundle.load(primaryAsset);
    final bangla = pw.Font.ttf(bytes);
    _cache = PdfFontRegistry._(bangla, pw.Font.helvetica());
    return _cache!;
  }

  /// Clears cached fonts (useful in tests).
  static void resetCache() => _cache = null;

  pw.ThemeData get theme => pw.ThemeData.withFont(
        base: bangla,
        bold: bangla,
        italic: bangla,
        boldItalic: bangla,
      );

  /// Standard style — always [FontWeight.normal] to preserve Bengali shaping.
  pw.TextStyle style({
    double fontSize = 11,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.FontStyle fontStyle = pw.FontStyle.normal,
  }) {
    return pw.TextStyle(
      font: bangla,
      fontFallback: [_fallback],
      fontSize: emphasize ? fontSize * 1.08 : fontSize,
      color: color,
      fontWeight: pw.FontWeight.normal,
      fontStyle: fontStyle,
    );
  }
}
