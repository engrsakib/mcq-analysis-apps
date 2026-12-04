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

    test('preserves spaces between normal Bengali words', () {
      const text = '৩৬১ এর ৪র্থ সমানুপাতিক কোনটি?';
      expect(MathContentUtils.normalizeBanglaSpacing(text), text);
    });

    test('preserves database prose spaces during hybrid parsing', () {
      const text = 'একটি বর্গের ক্ষেত্রফল ১২ বর্গ সে.মি. হলে এর কর্ণের দৈর্ঘ্য কত?';
      final segments = MathContentUtils.parseHybridContent(text);
      expect(segments.length, 1);
      expect(segments.first.content, text);
    });

    test('keeps normal English sentence spacing', () {
      const text = "The antonym of the word ‘Benign’ is —";
      final segments = MathContentUtils.parseHybridContent(text);
      expect(segments.length, 1);
      expect(segments.first.isMath, isFalse);
      expect(segments.first.content, text);
    });

    test('repairs only short OCR-spaced Bengali runs', () {
      expect(
        MathContentUtils.normalizeBanglaSpacing('হ ল ে এর'),
        'হলে এর',
      );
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

    test('tryComposeUnifiedHybridLatex composes Q4 multi-clause stem', () {
      const raw = 'x-y=3 হলে xy=24 হলে x+y এর মান −';
      final composed = MathContentUtils.tryComposeUnifiedHybridLatex(raw);
      expect(composed, isNotNull);
      expect(composed!, contains(r'\;'));
      expect(composed, contains('x-y=3'));
      expect(composed, contains('xy=24'));
      expect(composed, contains('x+y'));
      expect(composed, contains('হলে'));
    });

    test('tryComposeUnifiedHybridLatex composes Q15 spaced superscript stem', () {
      const raw = 'x-y=3 হলে x ^{ 2}-y^2-9xyএর মান −';
      final composed = MathContentUtils.tryComposeUnifiedHybridLatex(raw);
      expect(composed, isNotNull);
      expect(composed!, contains('x^{2}'));
      expect(composed, isNot(contains('{ 2 }')));
    });

    test('tryComposeUnifiedHybridLatex splits math between Bengali clauses', () {
      const raw = 'x-y=3 হলে x²-y²-9xy এর মান';
      final composed = MathContentUtils.tryComposeUnifiedHybridLatex(raw);
      expect(composed, isNotNull);
      expect(composed!, contains('x-y=3'));
      expect(composed, contains(r'\text{'));
      expect(composed, contains('x^2'));
      expect(composed, contains('হলে'));
      expect(composed, contains('এর মান'));
    });

    test('normalizeUnicodeMathScripts converts x² to x^2', () {
      expect(
        MathContentUtils.normalizeUnicodeMathScripts('x²-y²'),
        'x^2-y^2',
      );
    });

    test('tryComposeUnifiedHybridLatex builds math with Bengali text block', () {
      const raw = 'x^2 - y^2 + 2y - 1 এর একটি উৎপাদক';
      final composed = MathContentUtils.tryComposeUnifiedHybridLatex(raw);
      expect(composed, isNotNull);
      expect(composed!, contains('x^2'));
      expect(composed, contains(r'\text{'));
      expect(composed, contains('এর একটি উৎপাদক'));
    });

    test('tryComposeUnifiedHybridLatex keeps existing \\text{} blocks', () {
      const raw = r'\sin75^{\circ}\text{ এর সঠিক মান কোনটি?}';
      final composed = MathContentUtils.tryComposeUnifiedHybridLatex(raw);
      expect(composed, isNotNull);
      expect(composed!, contains(r'\sin'));
      expect(composed, contains(r'\text{'));
    });

    test('coalesceConsecutiveMathSegments merges split operator chunks', () {
      final merged = MathContentUtils.coalesceConsecutiveMathSegments([
        const MathContentSegment(isMath: true, content: 'x^2'),
        const MathContentSegment(isMath: true, content: '- y^2'),
      ]);
      expect(merged.length, 1);
      expect(merged.first.content, 'x^2-y^2');
    });

    test('prepareLatexForRender strips ZWSP inside superscripts', () {
      const broken = 'x^2 - y\u200B^2 + 2y - 1';
      final prepared = MathContentUtils.prepareLatexForRender(broken);
      expect(prepared, isNot(contains('\u200B')));
      expect(prepared, contains('y^2'));
    });

    test('proseAfterMathSpacing adds thin space before Bengali tail', () {
      final spaced = MathContentUtils.proseAfterMathSpacing(
        'x^2-y^2+2y-1',
        'এর একটি উৎপাদক',
      );
      expect(spaced.startsWith('\u2009'), isTrue);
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
