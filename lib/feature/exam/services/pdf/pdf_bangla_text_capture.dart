import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:screenshot/screenshot.dart';

import '../../../../core/utils/math_content_utils.dart';
import 'pdf_image_embed.dart';

/// Renders Bangla text via Flutter [Text] + SolaimanLipi and captures PNG bytes.
///
/// Flutter's text engine shapes Bengali conjuncts correctly; embedding the
/// resulting image guarantees visual fidelity inside the pdf package.
class PdfBanglaTextCapture {
  PdfBanglaTextCapture._();

  static final Map<String, Uint8List> _cache = {};

  static Future<Uint8List?> capture(
    String text, {
    double maxWidth = 520,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
    Color backgroundColor = Colors.white,
    bool emphasize = false,
    TextAlign textAlign = TextAlign.left,
  }) async {
    try {
      final key =
          '$fontSize|$maxWidth|${textAlign.index}|$emphasize|${color.hashCode}|$backgroundColor|$text';
      if (text.trim().isEmpty) return null;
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
              child: Text(
                text,
                textAlign: textAlign,
                style: TextStyle(
                  fontFamily: MathContentUtils.banglaFontFamily,
                  fontSize: fontSize,
                  color: _toFlutterColor(color),
                  fontWeight: emphasize ? FontWeight.w600 : FontWeight.normal,
                  height: 1.15,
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

  static Future<pw.Widget?> textToPdfImage(
    String text, {
    double maxWidth = 520,
    double fontSize = 10,
    PdfColor color = PdfColors.black,
    Color backgroundColor = Colors.white,
    bool emphasize = false,
    pw.TextAlign align = pw.TextAlign.start,
    double? maxHeight,
  }) async {
    final png = await capture(
      text,
      maxWidth: maxWidth,
      fontSize: fontSize,
      color: color,
      backgroundColor: backgroundColor,
      emphasize: emphasize,
      textAlign: _toFlutterAlign(align),
    );
    if (png == null) return null;
    return PdfImageEmbed.fromPng(png, maxWidth: maxWidth, maxHeight: maxHeight);
  }

  static Color _toFlutterColor(PdfColor color) {
    return Color.fromARGB(
      255,
      (color.red * 255).round().clamp(0, 255),
      (color.green * 255).round().clamp(0, 255),
      (color.blue * 255).round().clamp(0, 255),
    );
  }

  static TextAlign _toFlutterAlign(pw.TextAlign align) {
    return switch (align) {
      pw.TextAlign.center => TextAlign.center,
      pw.TextAlign.end || pw.TextAlign.right => TextAlign.right,
      pw.TextAlign.justify => TextAlign.justify,
      _ => TextAlign.left,
    };
  }

  static void clearCache() => _cache.clear();
}
