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
    });

    test('renders sqrt with Bengali digits as math', () {
      const option = r'\sqrt{২}';
      final segments = MathContentUtils.parseHybridContent(option);
      expect(segments.length, 1);
      expect(segments.first.isMath, isTrue);
      expect(
        MathContentUtils.prepareLatexForRender(segments.first.content),
        r'\sqrt{2}',
      );
    });

    test('converts unicode nth-root with Bengali digits', () {
      const option = '√[৩]{৮}';
      final segments = MathContentUtils.parseHybridContent(option);
      expect(segments.length, 1);
      expect(segments.first.isMath, isTrue);
      expect(
        MathContentUtils.prepareLatexForRender(segments.first.content),
        r'\sqrt[3]{8}',
      );
    });

    test('splits trig LaTeX before Bengali \\text{}', () {
      const line = r'\sin75^{\circ}\text{ এর সঠিক মান কোনটি?}';
      final segments = MathContentUtils.parseHybridContent(line);
      expect(segments.length, greaterThan(1));
      expect(segments.first.isMath, isTrue);
      expect(segments.first.content, contains(r'\sin'));
      expect(
        segments.any((s) => !s.isMath && s.content.contains('সঠিক')),
        isTrue,
      );
      expect(
        MathContentUtils.prepareLatexForRender(segments.first.content),
        contains(r'\sin 75'),
      );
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

    test('detects mixed Bangla and English on one line', () {
      const line = 'শিক্ষক নিবন্ধন Model Test-1 (Day 1, 2, 3)';
      expect(MathContentUtils.hasMixedScripts(line), isTrue);
      final segments = MathContentUtils.parseHybridContent(line);
      expect(segments.length, 1);
      expect(segments.first.content, line);
    });

    test('splits prose and inline LaTeX delimited with \$', () {
      final segments = MathContentUtils.parseHybridContent(
        r'Find $x^2 + y^2 = z^2$ value',
      );
      expect(segments.length, greaterThan(1));
      expect(segments.any((s) => s.isMath), isTrue);
      expect(segments.any((s) => !s.isMath), isTrue);
    });

    test('fill-in-the-blank underscores stay prose, not LaTeX', () {
      const line = 'The ___ water of this lake is ___';
      expect(MathContentUtils.shouldUseMathTex(line), isFalse);
      expect(MathContentUtils.containsFillInBlankMarkers(line), isTrue);

      final segments = MathContentUtils.parseHybridContent(line);
      expect(segments.length, 1);
      expect(segments.first.isMath, isFalse);
      expect(segments.first.content, contains('___'));
    });

    test('subscript underscore still treated as LaTeX', () {
      expect(MathContentUtils.shouldUseMathTex(r'x_2 + y_1'), isTrue);
    });

    test('splitPreservingFillInBlanks keeps blank tokens', () {
      const line = 'The ___ water of this lake is ___';
      final parts = MathContentUtils.splitPreservingFillInBlanks(line);
      expect(parts, contains('___'));
      expect(parts.join(), line);
    });

    test('normalizes spaced Bengali letters into one segment', () {
      const broken = r'\frac{a}{b}+\frac{b}{a}=1 হ ল ে, a^3+b^3 এর মান কত?';
      final segments = MathContentUtils.parseHybridContent(broken);
      final text = segments.where((s) => !s.isMath).map((s) => s.content).join();
      expect(text, contains('হলে'));
      expect(text, isNot(contains('হ ল')));
    });

    test('joins Bengali prose around inline math without extra spaces', () {
      final segments = MathContentUtils.parseHybridContent(
        r'\frac{a}{b}+\frac{b}{a}=1 হলে, $a^3+b^3$ এর মান কত?',
      );
      final joinedText =
          segments.where((s) => !s.isMath).map((s) => s.content).join('|');
      expect(joinedText, contains('হলে'));
      expect(joinedText, contains('এর মান'));
      expect(segments.any((s) => s.isMath), isTrue);
    });

    test('latexToPlainText converts common math to readable unicode', () {
      expect(
        MathContentUtils.latexToPlainText(r'$x^2 + y^2 = z^2$'),
        contains('x'),
      );
      expect(
        MathContentUtils.latexToPlainText(r'\alpha + \beta = \gamma'),
        contains('α'),
      );
      expect(
        MathContentUtils.latexToPlainText('বাংলা এবং English mixed'),
        contains('বাংলা'),
      );
    });
  });
}
