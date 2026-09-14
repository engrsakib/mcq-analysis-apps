import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import 'pdf_debug_log.dart';

/// Converts Flutter screenshot PNGs into correctly sized PDF images.
class PdfImageEmbed {
  PdfImageEmbed._();

  /// Must match [ScreenshotController.captureFromWidget] pixelRatio.
  static const capturePixelRatio = 2.0;

  /// Max image height on page 1 (full content area, pt).
  static const pageMaxImageHeight = 620.0;

  /// Max image height on pages with footer (pt).
  static const pageSafeImageHeight = 480.0;

  static int? pngWidthPx(Uint8List bytes) {
    if (bytes.length < 24 ||
        bytes[0] != 0x89 ||
        bytes[1] != 0x50 ||
        bytes[2] != 0x4E ||
        bytes[3] != 0x47) {
      return null;
    }
    return (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
  }

  static int? pngHeightPx(Uint8List bytes) {
    if (bytes.length < 24) return null;
    return (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
  }

  static double _resolveHeightCap(double? maxHeight) {
    final requested = maxHeight ?? pageMaxImageHeight;
    return requested.clamp(1.0, pageSafeImageHeight);
  }

  /// Embeds [png] with explicit pt dimensions capped by [maxWidth]/[maxHeight].
  static pw.Widget fromPng(
    Uint8List png, {
    double pixelRatio = capturePixelRatio,
    double? maxWidth,
    double? maxHeight,
  }) {
    final heightCap = _resolveHeightCap(maxHeight);
    final pxW = pngWidthPx(png);
    final pxH = pngHeightPx(png);

    if (pxW == null || pxH == null || pxW <= 0 || pxH <= 0) {
      // #region agent log
      PdfDebugLog.log(
        hypothesisId: 'A',
        location: 'pdf_image_embed.dart:fromPng:fallback',
        message: 'PNG IHDR missing — bounded fallback',
        data: {
          'pngBytes': png.length,
          'maxWidth': maxWidth,
          'heightCap': heightCap,
        },
      );
      // #endregion
      return _boundedImage(
        png,
        pixelRatio: pixelRatio,
        maxWidth: maxWidth ?? 480,
        maxHeight: heightCap,
      );
    }

    var widthPt = pxW / pixelRatio;
    var heightPt = pxH / pixelRatio;

    if (maxWidth != null && widthPt > maxWidth) {
      final scale = maxWidth / widthPt;
      widthPt = maxWidth;
      heightPt = heightPt * scale;
    }

    if (heightPt > heightCap) {
      // #region agent log
      PdfDebugLog.log(
        hypothesisId: 'B',
        location: 'pdf_image_embed.dart:fromPng:scale-down',
        message: 'Large PNG scaled down',
        data: {
          'logicalH': pxH / pixelRatio,
          'heightCap': heightCap,
          'maxWidth': maxWidth,
        },
      );
      // #endregion
      final scale = heightCap / heightPt;
      heightPt = heightCap;
      widthPt = widthPt * scale;
    }

    widthPt = widthPt.clamp(1.0, 2000.0);
    heightPt = heightPt.clamp(1.0, 2000.0);

    return pw.Image(
      pw.MemoryImage(png, dpi: 72.0 * pixelRatio),
      width: widthPt,
      height: heightPt,
      fit: pw.BoxFit.contain,
    );
  }

  static pw.Widget _boundedImage(
    Uint8List png, {
    required double pixelRatio,
    required double maxWidth,
    required double maxHeight,
  }) {
    final safeMaxWidth = maxWidth.clamp(1.0, 2000.0);
    final safeMaxHeight = maxHeight.clamp(1.0, 2000.0);

    return pw.Container(
      width: safeMaxWidth,
      constraints: pw.BoxConstraints(
        minWidth: 1,
        minHeight: 1,
        maxWidth: safeMaxWidth,
        maxHeight: safeMaxHeight,
      ),
      alignment: pw.Alignment.centerLeft,
      child: pw.Image(
        pw.MemoryImage(png, dpi: 72.0 * pixelRatio),
        fit: pw.BoxFit.contain,
      ),
    );
  }
}
