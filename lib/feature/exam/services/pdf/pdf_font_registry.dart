import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/math_content_utils.dart';

/// Loads Unicode fonts for PDF export.
///
/// - [latin]: Helvetica (reliable Latin, digits, punctuation in the pdf engine)
/// - [bangla]: SolaimanLipi TTF (Bangla fallback paths only; conjuncts use screenshots)
class PdfFontRegistry {
  PdfFontRegistry._({
    required this.latin,
    required this.latinBold,
    required this.latinItalic,
    required this.latinBoldItalic,
    required this.bangla,
  });

  final pw.Font latin;
  final pw.Font latinBold;
  final pw.Font latinItalic;
  final pw.Font latinBoldItalic;
  final pw.Font bangla;

  static const banglaAsset = 'assets/fonts/SolaimanLipi.ttf';

  static PdfFontRegistry? _cache;

  static Future<PdfFontRegistry> load() async {
    if (_cache != null) return _cache!;

    final fontData = await rootBundle.load(banglaAsset);
    final banglaFont = pw.Font.ttf(fontData);

    _cache = PdfFontRegistry._(
      latin: pw.Font.helvetica(),
      latinBold: pw.Font.helveticaBold(),
      latinItalic: pw.Font.helveticaOblique(),
      latinBoldItalic: pw.Font.helveticaBoldOblique(),
      bangla: banglaFont,
    );
    return _cache!;
  }

  static void resetCache() => _cache = null;

  static const bodyFontSize = 10.0;

  static bool usesBanglaFont(String text) =>
      MathContentUtils.containsBangla(text);

  /// Latin/English labels, numbers, and punctuation.
  pw.TextStyle latinStyle({
    double fontSize = bodyFontSize,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.FontStyle fontStyle = pw.FontStyle.normal,
  }) {
    final pw.Font font;
    if (emphasize && fontStyle == pw.FontStyle.italic) {
      font = latinBoldItalic;
    } else if (emphasize) {
      font = latinBold;
    } else if (fontStyle == pw.FontStyle.italic) {
      font = latinItalic;
    } else {
      font = latin;
    }

    return pw.TextStyle(
      inherit: true,
      font: font,
      fontSize: emphasize ? fontSize * 1.08 : fontSize,
      color: color,
      fontWeight: emphasize ? pw.FontWeight.bold : pw.FontWeight.normal,
      fontStyle: fontStyle,
    );
  }

  /// Bangla-only native PDF text (simple fallback; complex conjuncts use screenshots).
  pw.TextStyle banglaStyle({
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

  /// Picks Latin or Bangla font based on script content.
  pw.TextStyle styleFor(
    String content, {
    double fontSize = bodyFontSize,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.FontStyle fontStyle = pw.FontStyle.normal,
  }) {
    if (usesBanglaFont(content)) {
      return banglaStyle(
        fontSize: fontSize,
        color: color,
        emphasize: emphasize,
        fontStyle: fontStyle,
      );
    }

    return latinStyle(
      fontSize: fontSize,
      color: color,
      emphasize: emphasize,
      fontStyle: fontStyle,
    );
  }

  /// Default PDF text style — Latin for English UI strings.
  pw.TextStyle style({
    double fontSize = bodyFontSize,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.FontStyle fontStyle = pw.FontStyle.normal,
  }) =>
      latinStyle(
        fontSize: fontSize,
        color: color,
        emphasize: emphasize,
        fontStyle: fontStyle,
      );

  pw.ThemeData get theme {
    final base = pw.ThemeData.withFont(
      base: latin,
      bold: latinBold,
      italic: latinItalic,
      boldItalic: latinBoldItalic,
    );

    return base.copyWith(
      defaultTextStyle: latinStyle(
        fontSize: bodyFontSize,
        color: PdfColors.black,
      ),
    );
  }
}
