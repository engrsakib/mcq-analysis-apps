import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Loads and caches SolaimanLipi for PDF export.
///
/// All PDF text must use [bangla] as the primary font. Do not attach Helvetica
/// as [fontFallback] on Bangla lines — it breaks conjunct shaping in the pdf
/// engine.
class PdfFontRegistry {
  PdfFontRegistry._(this.bangla);

  final pw.Font bangla;

  static const primaryAsset = 'assets/fonts/SolaimanLipi.ttf';

  static PdfFontRegistry? _cache;

  static Future<PdfFontRegistry> load() async {
    if (_cache != null) return _cache!;

    final fontData = await rootBundle.load(primaryAsset);
    final banglaFont = pw.Font.ttf(fontData);
    _cache = PdfFontRegistry._(banglaFont);
    return _cache!;
  }

  /// Clears cached fonts (useful in tests).
  static void resetCache() => _cache = null;

  static const bodyFontSize = 10.0;

  /// Safe [pw.TextStyle] for PDF widgets — always sets [color] explicitly.
  pw.TextStyle style({
    double fontSize = bodyFontSize,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.FontStyle fontStyle = pw.FontStyle.normal,
  }) {
    return pw.TextStyle(
      inherit: true,
      font: bangla,
      fontSize: emphasize ? fontSize * 1.08 : fontSize,
      color: color,
      fontWeight: pw.FontWeight.normal,
      fontStyle: fontStyle,
    );
  }

  pw.ThemeData get theme {
    final base = pw.ThemeData.withFont(
      base: bangla,
      bold: bangla,
      italic: bangla,
      boldItalic: bangla,
    );
    // Partial override with inherit:true merges into the full theme style safely.
    return base.copyWith(
      defaultTextStyle: pw.TextStyle(
        inherit: true,
        font: bangla,
        fontSize: bodyFontSize,
        color: PdfColors.black,
      ),
    );
  }
}
