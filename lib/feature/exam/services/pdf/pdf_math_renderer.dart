import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/math_content_utils.dart';
import 'pdf_content_parser.dart';
import 'pdf_font_registry.dart';
import 'pdf_math_image_capture.dart';
import 'pdf_rich_text_builder.dart';

class MathRenderResult {
  final String text;
  final bool needsImageFallback;

  const MathRenderResult({
    required this.text,
    this.needsImageFallback = false,
  });
}

/// Phase 1: Unicode LaTeX formatting. Phase 2: widget-to-PNG image fallback.
class PdfMathRenderer {
  PdfMathRenderer._();

  static final RegExp _unrenderedLatexPattern = RegExp(
    r'\\(?:frac|sqrt|sum|int|lim|left|right|text|begin|end|[a-zA-Z]+)|'
    r'\$\$|\$[^$]+\$|\\\(|\\\[',
  );

  static MathRenderResult formatForPdf(String input) {
    if (input.trim().isEmpty) {
      return const MathRenderResult(text: '');
    }

    final text = _enhanceLatexConversion(input);
    final needsFallback =
        looksLikeUnrenderedLatex(text) || _isComplexLatex(input);

    return MathRenderResult(
      text: text,
      needsImageFallback: needsFallback,
    );
  }

  static bool _isComplexLatex(String input) {
    return RegExp(
      r'\\begin\{|\\end\{|\\array|\\matrix|\\align|\\cases|\\pmatrix',
    ).hasMatch(input);
  }

  static bool looksLikeUnrenderedLatex(String text) {
    if (text.trim().isEmpty) return false;
    return _unrenderedLatexPattern.hasMatch(text);
  }

  static String _enhanceLatexConversion(String input) {
    var text = MathContentUtils.latexToPlainText(input);

    text = text.replaceAllMapped(
      RegExp(r'√\s*\(([^)]+)\)'),
      (m) => '√(${m.group(1)?.trim()})',
    );

    text = text.replaceAllMapped(
      RegExp(r'(\w+)\s*/\s*(\w+)'),
      (m) => '${m.group(1)}/${m.group(2)}',
    );

    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Renders content — uses image fallback when Unicode conversion is insufficient.
  static Future<pw.Widget> render({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 11,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
  }) async {
    final segments = PdfContentParser.parse(content);
    if (segments.isEmpty) return pw.SizedBox.shrink();

    if (!PdfContentParser.needsAnyImageFallback(segments)) {
      return PdfRichTextBuilder.build(
        fonts: fonts,
        content: content,
        fontSize: fontSize,
        color: color,
        emphasize: emphasize,
        align: align,
      );
    }

    final children = <pw.Widget>[];
    for (final segment in segments) {
      if (segment.needsImageFallback && segment.kind == SegmentKind.math) {
        final png = await PdfMathImageCapture.capture(segment.raw);
        if (png != null) {
          children.add(
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 4),
              child: pw.Image(
                pw.MemoryImage(png),
                fit: pw.BoxFit.contain,
              ),
            ),
          );
          continue;
        }
      }

      children.add(
        PdfRichTextBuilder.buildFromSegments(
          fonts: fonts,
          segments: [segment],
          fontSize: fontSize,
          color: color,
          emphasize: emphasize && segment.kind == SegmentKind.prose,
          align: align,
        ),
      );
    }

    if (children.length == 1) return children.first;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: children,
    );
  }
}
