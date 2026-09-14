import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:screenshot/screenshot.dart';

import '../../../../core/utils/math_content_utils.dart';
import 'pdf_image_embed.dart';

/// Renders LaTeX via [Math.tex] off-screen and captures PNG bytes for PDF embed.
class PdfMathImageCapture {
  PdfMathImageCapture._();

  static final Map<String, Uint8List> _cache = {};

  /// Uses the same size as body text for readable inline math.
  static double compactFontSize(double baseFontSize) => baseFontSize;

  static Future<Uint8List?> capture(
    String latex, {
    double maxWidth = 480,
    double fontSize = 10,
    Color textColor = Colors.black,
  }) async {
    try {
      final prepared = MathContentUtils.prepareLatexForRender(latex);
      final key = '$fontSize|$maxWidth|${textColor.toARGB32()}|$prepared';
      if (prepared.isEmpty) return null;
      if (_cache.containsKey(key)) return _cache[key];

      WidgetsFlutterBinding.ensureInitialized();

      final controller = ScreenshotController();
      final png = await controller.captureFromWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Material(
            type: MaterialType.transparency,
            color: Colors.transparent,
            child: Container(
              color: Colors.transparent,
              constraints: BoxConstraints(maxWidth: maxWidth),
              padding: EdgeInsets.zero,
              child: Math.tex(
                prepared,
                mathStyle: MathStyle.text,
                textStyle: TextStyle(
                  fontSize: fontSize,
                  color: textColor,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
        delay: const Duration(milliseconds: 20),
        pixelRatio: PdfImageEmbed.capturePixelRatio,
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
    double? maxHeight,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
  }) async {
    final png = await capture(
      latex,
      maxWidth: maxWidth,
      fontSize: compactFontSize(fontSize),
      textColor: _toFlutterColor(color),
    );
    if (png == null) return null;
    return PdfImageEmbed.fromPng(
      png,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  static Color _toFlutterColor(PdfColor color) {
    return Color.fromARGB(
      255,
      (color.red * 255).round().clamp(0, 255),
      (color.green * 255).round().clamp(0, 255),
      (color.blue * 255).round().clamp(0, 255),
    );
  }

  static void clearCache() => _cache.clear();
}
