import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../utils/mcq_answer_utils.dart';
import 'pdf_image_embed.dart';

/// Fetches Cloudinary (or HTTPS image) bytes once per PDF build and embeds in PDF.
class PdfNetworkImage {
  PdfNetworkImage._();

  static final Map<String, Uint8List> _cache = <String, Uint8List>{};

  static void clearCacheForBuild() => _cache.clear();

  static bool isAllowedImageUrl(String url) {
    final lower = url.trim().toLowerCase();
    if (!(lower.startsWith('http://') || lower.startsWith('https://'))) {
      return false;
    }
    return lower.contains('res.cloudinary.com') ||
        lower.contains('.jpg') ||
        lower.contains('.jpeg') ||
        lower.contains('.png');
  }

  static Future<Uint8List?> fetchBytes(String url) async {
    final trimmed = url.trim();
    if (!isAllowedImageUrl(trimmed)) return null;

    final cached = _cache[trimmed];
    if (cached != null) return cached;

    try {
      final response = await http.get(Uri.parse(trimmed));
      if (response.statusCode != 200) return null;
      final bytes = response.bodyBytes;
      if (bytes.isEmpty) return null;
      _cache[trimmed] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static Future<pw.Widget?> embed(
    String url, {
    double? maxWidth,
    double? maxHeight,
  }) async {
    final bytes = await fetchBytes(url);
    if (bytes == null) return null;
    return PdfImageEmbed.fromPng(
      bytes,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  static Future<pw.Widget> embedOrFallback(
    String url, {
    double? maxWidth,
    double? maxHeight,
    String fallbackLabel = 'Image unavailable',
  }) async {
    final widget = await embed(url, maxWidth: maxWidth, maxHeight: maxHeight);
    if (widget != null) return widget;
    return pw.Text(
      fallbackLabel,
      style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
    );
  }

  /// Option body: optional network image + optional rendered text.
  static Future<pw.Widget> buildMcqOptionBody({
    required String optionValue,
    required Future<pw.Widget> Function(String text) renderText,
    double? maxWidth,
    double? maxHeight,
  }) async {
    final content = parseMcqOption(optionValue);
    final parts = <pw.Widget>[];

    if (content.hasImage) {
      parts.add(
        await embedOrFallback(
          content.imageUrl,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        ),
      );
    }

    if (content.hasText) {
      if (parts.isNotEmpty) parts.add(pw.SizedBox(height: 3));
      parts.add(await renderText(content.text));
    } else if (!content.hasImage) {
      parts.add(await renderText(mcqOptionDisplayText(optionValue)));
    }

    if (parts.isEmpty) {
      return pw.SizedBox.shrink();
    }
    if (parts.length == 1) return parts.first;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisSize: pw.MainAxisSize.min,
      children: parts,
    );
  }
}
