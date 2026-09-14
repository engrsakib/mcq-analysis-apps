import 'package:flutter/material.dart' show Color, Colors;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'pdf_bangla_text_capture.dart';
import 'pdf_bangla_text_utils.dart';
import 'pdf_content_parser.dart';
import 'pdf_debug_log.dart';
import 'pdf_font_registry.dart';
import 'pdf_image_embed.dart';
import 'pdf_math_image_capture.dart';
import 'pdf_rich_text_builder.dart';

/// Unified PDF content renderer — Bangla via screenshot, LaTeX via Math.tex PNG.
class PdfContentRenderer {
  PdfContentRenderer._();

  /// Renders plain text (labels, names, titles) with Bangla image fallback.
  static Future<pw.Widget> renderPlainText({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
    Color backgroundColor = Colors.transparent,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
    double maxWidth = 520,
    double? maxHeight,
  }) async {
    final parts = await renderPlainTextParts(
      fonts: fonts,
      content: content,
      fontSize: fontSize,
      color: color,
      backgroundColor: backgroundColor,
      emphasize: emphasize,
      align: align,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
    if (parts.isEmpty) return pw.SizedBox.shrink();
    if (parts.length == 1) return parts.first;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisSize: pw.MainAxisSize.min,
      children: parts,
    );
  }

  static Future<List<pw.Widget>> renderPlainTextParts({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
    Color backgroundColor = Colors.transparent,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
    double maxWidth = 520,
    double? maxHeight,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return const [];

    if (PdfBanglaTextUtils.needsImageCapture(trimmed)) {
      final image = await PdfBanglaTextCapture.textToPdfImage(
        trimmed,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        fontSize: fontSize * (emphasize ? 1.08 : 1),
        color: color,
        backgroundColor: backgroundColor,
        emphasize: emphasize,
        align: align,
      );
      if (image != null) return [image];
    }

    return [
      PdfRichTextBuilder.build(
        fonts: fonts,
        content: trimmed,
        fontSize: fontSize,
        color: color,
        emphasize: emphasize,
        align: align,
      ),
    ];
  }

  /// Renders exam content that may contain Bangla prose and/or LaTeX math.
  static Future<pw.Widget> render({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
    Color backgroundColor = Colors.transparent,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
    double maxWidth = 520,
    double? maxHeight,
  }) async {
    final parts = await renderParts(
      fonts: fonts,
      content: content,
      fontSize: fontSize,
      color: color,
      backgroundColor: backgroundColor,
      emphasize: emphasize,
      align: align,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
    if (parts.isEmpty) return pw.SizedBox.shrink();
    if (parts.length == 1) return parts.first;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisSize: pw.MainAxisSize.min,
      children: parts,
    );
  }

  /// Flat segment list — each part stays within [maxHeight] budget.
  static Future<List<pw.Widget>> renderParts({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
    Color backgroundColor = Colors.transparent,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
    double maxWidth = 520,
    double? maxHeight,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return const [];

    final segments = PdfContentParser.parse(trimmed);
    if (segments.isEmpty) return const [];

    final hasMath = PdfContentParser.hasMathSegments(segments);
    final needsLatexImages = PdfContentParser.needsAnyImageFallback(segments);

    if (!hasMath && PdfBanglaTextUtils.needsImageCapture(trimmed)) {
      return renderPlainTextParts(
        fonts: fonts,
        content: trimmed,
        fontSize: fontSize,
        color: color,
        backgroundColor: backgroundColor,
        emphasize: emphasize,
        align: align,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
    }

    if (!hasMath && !needsLatexImages) {
      return renderPlainTextParts(
        fonts: fonts,
        content: trimmed,
        fontSize: fontSize,
        color: color,
        backgroundColor: backgroundColor,
        emphasize: emphasize,
        align: align,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
    }

    final segmentCount = segments.length;
    final perSegmentMax = _perSegmentMaxHeight(maxHeight, segmentCount);

    // #region agent log
    if (segmentCount > 1) {
      PdfDebugLog.log(
        hypothesisId: 'C',
        location: 'pdf_content_renderer.dart:renderParts',
        message: 'Multi-segment content split',
        data: {
          'segmentCount': segmentCount,
          'maxHeight': maxHeight,
          'perSegmentMax': perSegmentMax,
          'preview': trimmed.length > 60
              ? '${trimmed.substring(0, 60)}…'
              : trimmed,
        },
      );
    }
    // #endregion

    final parts = <pw.Widget>[];
    for (final segment in segments) {
      parts.add(
        await _renderSegment(
          fonts: fonts,
          segment: segment,
          fontSize: fontSize,
          color: color,
          backgroundColor: backgroundColor,
          emphasize: emphasize,
          align: align,
          maxWidth: maxWidth,
          maxHeight: perSegmentMax,
        ),
      );
    }
    return parts;
  }

  static double? _perSegmentMaxHeight(double? maxHeight, int segmentCount) {
    if (maxHeight == null || segmentCount <= 1) return maxHeight;
    return (maxHeight / segmentCount).clamp(14.0, PdfImageEmbed.pageSafeImageHeight);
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
    double? maxHeight,
  }) async {
    if (segment.kind == SegmentKind.math) {
      final image = await PdfMathImageCapture.latexToPdfImage(
        segment.raw,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        fontSize: fontSize,
        color: color,
      );
      if (image != null) {
        return pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 1),
          child: image,
        );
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
        maxHeight: maxHeight,
        fontSize: fontSize * (emphasize ? 1.08 : 1),
        color: color,
        backgroundColor: backgroundColor,
        emphasize: emphasize,
        align: align,
      );
      if (image != null) {
        return pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 1),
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
