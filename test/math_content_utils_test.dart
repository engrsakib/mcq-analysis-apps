import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/core/utils/math_content_utils.dart';

void main() {
  group('MathContentUtils', () {
    test('detects Bangla characters', () {
      expect(MathContentUtils.containsBangla('বেগ = দূরত্ব'), isTrue);
      expect(MathContentUtils.containsBangla(r'\frac{1}{2}'), isFalse);
    });

    test('pure Bangla equation is a single text segment', () {
      final segments =
          MathContentUtils.parseHybridContent('বেগ = দূরত্ব ÷ সময়');
      expect(segments.length, 1);
      expect(segments.first.isMath, isFalse);
      expect(segments.first.content, contains('বেগ'));
    });

    test('pure LaTeX is a single math segment', () {
      final segments = MathContentUtils.parseHybridContent(r'\frac{a}{b}');
      expect(segments.length, 1);
      expect(segments.first.isMath, isTrue);
    });

    test('extracts \\text{} as Flutter text segment', () {
      final segments = MathContentUtils.parseHybridContent(
        r'x = \text{মোট খরচ} + 5',
      );
      expect(segments.any((s) => !s.isMath && s.content.contains('মোট')), isTrue);
      expect(segments.any((s) => s.isMath), isTrue);
    });

    test('shouldUseMathTex for LaTeX commands', () {
      expect(MathContentUtils.shouldUseMathTex(r'\frac{1}{2}'), isTrue);
      expect(MathContentUtils.shouldUseMathTex('x^2 + y_1'), isTrue);
    });

    test('applies SolaimanLipi for Bangla content', () {
      const base = TextStyle(fontSize: 14);
      final styled =
          MathContentUtils.resolveTextStyle(base, 'বাংলা টেক্সট');
      expect(styled.fontFamily, MathContentUtils.banglaFontFamily);
    });
  });
}
