import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'pdf_content_parser.dart';
import 'pdf_font_registry.dart';

/// Builds native pw.Text widgets for English-only PDF lines.
class PdfRichTextBuilder {
  PdfRichTextBuilder._();

  static pw.Widget build({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 11,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
  }) {
    final segments = PdfContentParser.parse(content);
    return buildFromSegments(
      fonts: fonts,
      segments: segments,
      fontSize: fontSize,
      color: color,
      emphasize: emphasize,
      align: align,
    );
  }

  static pw.Widget buildFromSegments({
    required PdfFontRegistry fonts,
    required List<PdfContentSegment> segments,
    double fontSize = 11,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
  }) {
    if (segments.isEmpty) return pw.SizedBox.shrink();

    final proseOnly = segments.every((s) => s.kind == SegmentKind.prose);
    if (proseOnly) {
      final combined = segments.map((s) => s.displayText).join();
      if (combined.trim().isEmpty) return pw.SizedBox.shrink();

      return pw.Text(
        combined,
        textAlign: align,
        style: _textStyle(
          fonts: fonts,
          fontSize: fontSize,
          color: color,
          emphasize: emphasize,
        ),
      );
    }

    return pw.RichText(
      textAlign: align,
      text: pw.TextSpan(
        children: segments.map((segment) {
          final isMath = segment.kind == SegmentKind.math;
          return pw.TextSpan(
            text: segment.displayText,
            style: _textStyle(
              fonts: fonts,
              fontSize: isMath ? fontSize * 0.95 : fontSize,
              color: color,
              emphasize: emphasize && !isMath,
              fontStyle:
                  isMath ? pw.FontStyle.italic : pw.FontStyle.normal,
            ),
          );
        }).toList(),
      ),
    );
  }

  static pw.TextStyle _textStyle({
    required PdfFontRegistry fonts,
    required double fontSize,
    required PdfColor color,
    bool emphasize = false,
    pw.FontStyle fontStyle = pw.FontStyle.normal,
  }) {
    return pw.TextStyle(
      font: fonts.bangla,
      fontSize: emphasize ? fontSize * 1.08 : fontSize,
      color: color,
      fontWeight: pw.FontWeight.normal,
      fontStyle: fontStyle,
    );
  }
}
