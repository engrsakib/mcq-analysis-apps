import 'package:flutter/material.dart' show Color, Colors;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'pdf_bangla_text_capture.dart';
import 'pdf_bangla_text_utils.dart';
import 'pdf_content_parser.dart';
import 'pdf_font_registry.dart';
import 'pdf_math_image_capture.dart';
import 'pdf_rich_text_builder.dart';

/// Unified PDF content renderer — Bangla via screenshot, LaTeX via Math.tex PNG.
class PdfContentRenderer {
  PdfContentRenderer._();

  /// Renders plain text (labels, names, titles) with Bangla image fallback.
  static Future<pw.Widget> renderPlainText({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 11,
    PdfColor color = PdfColors.black,
    Color backgroundColor = Colors.white,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
    double maxWidth = 520,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return pw.SizedBox.shrink();

    if (PdfBanglaTextUtils.needsImageCapture(trimmed)) {
      final image = await PdfBanglaTextCapture.textToPdfImage(
        trimmed,
        maxWidth: maxWidth,
        fontSize: fontSize * (emphasize ? 1.08 : 1),
        color: color,
        backgroundColor: backgroundColor,
        emphasize: emphasize,
        align: align,
      );
      if (image != null) return image;
    }

    return PdfRichTextBuilder.build(
      fonts: fonts,
      content: trimmed,
      fontSize: fontSize,
      color: color,
      emphasize: emphasize,
      align: align,
    );
  }

  /// Renders exam content that may contain Bangla prose and/or LaTeX math.
  static Future<pw.Widget> render({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 11,
    PdfColor color = PdfColors.black,
    Color backgroundColor = Colors.white,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
    double maxWidth = 520,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return pw.SizedBox.shrink();

    final segments = PdfContentParser.parse(trimmed);
    if (segments.isEmpty) return pw.SizedBox.shrink();

    final hasMath = PdfContentParser.hasMathSegments(segments);
    final needsLatexImages = PdfContentParser.needsAnyImageFallback(segments);

    if (!hasMath && PdfBanglaTextUtils.needsImageCapture(trimmed)) {
      final image = await PdfBanglaTextCapture.textToPdfImage(
        trimmed,
        maxWidth: maxWidth,
        fontSize: fontSize * (emphasize ? 1.08 : 1),
        color: color,
        backgroundColor: backgroundColor,
        emphasize: emphasize,
        align: align,
      );
      if (image != null) return image;
    }

    if (!hasMath && !needsLatexImages) {
      return renderPlainText(
        fonts: fonts,
        content: trimmed,
        fontSize: fontSize,
        color: color,
        backgroundColor: backgroundColor,
        emphasize: emphasize,
        align: align,
        maxWidth: maxWidth,
      );
    }

    final children = <pw.Widget>[];
    for (final segment in segments) {
      final widget = await _renderSegment(
        fonts: fonts,
        segment: segment,
        fontSize: fontSize,
        color: color,
        backgroundColor: backgroundColor,
        emphasize: emphasize,
        align: align,
        maxWidth: maxWidth,
      );
      children.add(widget);
    }

    if (children.length == 1) return children.first;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: children,
    );
  }

  static Future<pw.Widget> _renderSegment({
    required PdfFontRegistry fonts,
    required PdfContentSegment segment,
    required double fontSize,
    required PdfColor color,
    required Color backgroundColor,
    required bool emphasize,
    required pw.TextAlign align,
    required double maxWidth,
  }) async {
    if (segment.kind == SegmentKind.math) {
      if (segment.needsImageFallback) {
        final image =
            await PdfMathImageCapture.latexToPdfImage(segment.raw);
        if (image != null) {
          return pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            child: image,
          );
        }
      }

      return PdfRichTextBuilder.buildFromSegments(
        fonts: fonts,
        segments: [segment],
        fontSize: fontSize,
        color: color,
        emphasize: false,
        align: align,
      );
    }

    final prose = segment.displayText;
    if (PdfBanglaTextUtils.needsImageCapture(prose)) {
      final image = await PdfBanglaTextCapture.textToPdfImage(
        prose,
        maxWidth: maxWidth,
        fontSize: fontSize * (emphasize ? 1.08 : 1),
        color: color,
        backgroundColor: backgroundColor,
        emphasize: emphasize,
        align: align,
      );
      if (image != null) {
        return pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 2),
          child: image,
        );
      }
    }

    return PdfRichTextBuilder.buildFromSegments(
      fonts: fonts,
      segments: [segment],
      fontSize: fontSize,
      color: color,
      emphasize: emphasize,
      align: align,
    );
  }
}
