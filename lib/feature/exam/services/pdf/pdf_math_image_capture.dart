import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:screenshot/screenshot.dart';

import '../../../../core/utils/math_content_utils.dart';

/// Renders LaTeX via [Math.tex] off-screen and captures PNG bytes for PDF embed.
class PdfMathImageCapture {
  PdfMathImageCapture._();

  static final Map<String, Uint8List> _cache = {};

  static Future<Uint8List?> capture(
    String latex, {
    double maxWidth = 480,
  }) async {
    try {
      final key = latex.trim();
      if (key.isEmpty) return null;
      if (_cache.containsKey(key)) return _cache[key];

      WidgetsFlutterBinding.ensureInitialized();

      final prepared = MathContentUtils.prepareLatexForRender(latex);
      if (prepared.isEmpty) return null;

      final controller = ScreenshotController();
      final png = await controller.captureFromWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            color: Colors.white,
            constraints: BoxConstraints(maxWidth: maxWidth),
            padding: const EdgeInsets.all(4),
            child: Math.tex(
              prepared,
              mathStyle: MathStyle.text,
              textStyle: const TextStyle(
                fontSize: 14,
                color: Colors.black,
                height: 1.2,
              ),
            ),
          ),
        ),
        delay: const Duration(milliseconds: 20),
        pixelRatio: 2.0,
      );

      _cache[key] = png;
      return png;
    } catch (_) {
      return null;
    }
  }

  /// Returns a PDF image widget for the given LaTeX string, or null on failure.
  static Future<pw.Widget?> latexToPdfImage(
    String latex, {
    double maxWidth = 480,
  }) async {
    final png = await capture(latex, maxWidth: maxWidth);
    if (png == null) return null;
    return pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.contain);
  }

  static void clearCache() => _cache.clear();
}
