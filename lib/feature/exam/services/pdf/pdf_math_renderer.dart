import 'package:flutter/material.dart' show Color, Colors;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/math_content_utils.dart';
import 'pdf_content_renderer.dart';
import 'pdf_font_registry.dart';

class MathRenderResult {
  final String text;
  final bool needsImageFallback;

  const MathRenderResult({
    required this.text,
    this.needsImageFallback = false,
  });
}

/// LaTeX formatting helpers + async render entry point.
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

  /// Renders content — Bangla via screenshot, complex LaTeX via Math.tex PNG.
  static Future<pw.Widget> render({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
    double maxWidth = 520,
    double? maxHeight,
    Color backgroundColor = Colors.transparent,
  }) {
    return PdfContentRenderer.render(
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
  }

  static Future<List<pw.Widget>> renderParts({
    required PdfFontRegistry fonts,
    required String content,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
    double maxWidth = 520,
    double? maxHeight,
    Color backgroundColor = Colors.transparent,
  }) {
    return PdfContentRenderer.renderParts(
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
  }
}
