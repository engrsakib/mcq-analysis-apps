import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_bangla_text_utils.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_content_parser.dart';
import 'package:mcqanalysis/feature/exam/services/pdf/pdf_math_renderer.dart';

void main() {
  group('PdfBanglaTextUtils', () {
    test('leaves English-only text unchanged', () {
      const input = 'Model Test-1 (Day 1, 2, 3)';
      expect(PdfBanglaTextUtils.prepareForPdf(input), input);
    });

    test('flags Bangla strings for image capture', () {
      expect(PdfBanglaTextUtils.needsImageCapture('শিক্ষক'), isTrue);
      expect(PdfBanglaTextUtils.needsImageCapture('Model Test'), isFalse);
    });

    test('handles reph conjuncts without throwing', () {
      for (final word in ['শ্রবণ', 'পাঠক', 'পরিষ্কার', 'কালো', 'শিক্ষক', 'চর্চাপদ']) {
        expect(PdfBanglaTextUtils.needsImageCapture(word), isTrue);
      }
    });
  });

  group('PdfContentParser', () {
    test('mixed Bangla and English stays a single prose segment', () {
      const line = 'শিক্ষক নিবন্ধন Model Test-1 (Day 1, 2, 3)';
      final segments = PdfContentParser.parse(line);

      expect(segments.length, 1);
      expect(segments.first.kind, SegmentKind.prose);
      expect(segments.first.displayText, line);
    });

    test('splits prose and LaTeX segments', () {
      final segments = PdfContentParser.parse(r'Find $x^2 + y^2 = z^2$ value');
      expect(segments.length, greaterThan(1));
      expect(PdfContentParser.hasMathSegments(segments), isTrue);
      expect(segments.any((s) => s.kind == SegmentKind.prose), isTrue);
      expect(segments.any((s) => s.kind == SegmentKind.math), isTrue);
    });

    test('splits prose and LaTeX with \\( \\) delimiters', () {
      final segments = PdfContentParser.parse(r'Find \(x^2 + y^2 = z^2\) value');
      expect(segments.length, greaterThan(1));
      expect(PdfContentParser.hasMathSegments(segments), isTrue);
    });
  });

  group('PdfMathRenderer', () {
    test('converts simple LaTeX to readable unicode', () {
      final result = PdfMathRenderer.formatForPdf(r'$x^2 + y^2 = z^2$');
      expect(result.text, contains('x'));
      expect(result.needsImageFallback, isFalse);
    });

    test('flags complex unrendered LaTeX for image fallback', () {
      final result = PdfMathRenderer.formatForPdf(r'\begin{matrix} a & b \\ c & d \end{matrix}');
      expect(result.needsImageFallback, isTrue);
    });

    test('looksLikeUnrenderedLatex detects backslash commands', () {
      expect(PdfMathRenderer.looksLikeUnrenderedLatex(r'\frac{a}{b}'), isTrue);
      expect(PdfMathRenderer.looksLikeUnrenderedLatex('বাংলা text'), isFalse);
    });
  });
}
