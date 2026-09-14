import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'pdf_content_parser.dart';
import 'pdf_font_registry.dart';

/// Builds native pw.Text widgets with script-aware font selection.
class PdfRichTextBuilder {
  PdfRichTextBuilder._();

  static pw.Widget build({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 10,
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
    double fontSize = 10,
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
        style: fonts.styleFor(
          combined,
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
          final text = segment.displayText;

          return pw.TextSpan(
            text: text,
            style: isMath
                ? fonts.latinStyle(
                    fontSize: fontSize * 0.95,
                    color: color,
                    fontStyle: pw.FontStyle.italic,
                  )
                : fonts.styleFor(
                    text,
                    fontSize: fontSize,
                    color: color,
                    emphasize: emphasize && !isMath,
                  ),
          );
        }).toList(),
      ),
    );
  }
}
