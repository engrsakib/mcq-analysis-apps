import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_image_embed.dart';

void main() {
  group('PdfImageEmbed', () {
    test('reads PNG IHDR dimensions', () {
      // Minimal valid PNG header: 100x20 pixels
      final png = Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // signature
        0x00, 0x00, 0x00, 0x0D, // IHDR length
        0x49, 0x48, 0x44, 0x52, // IHDR
        0x00, 0x00, 0x00, 0x64, // width = 100
        0x00, 0x00, 0x00, 0x14, // height = 20
      ]);

      expect(PdfImageEmbed.pngWidthPx(png), 100);
      expect(PdfImageEmbed.pngHeightPx(png), 20);
    });

    test('capturePixelRatio matches embed divisor', () {
      expect(PdfImageEmbed.capturePixelRatio, 2.0);
    });
  });
}
