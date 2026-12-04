import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/utils/math_content_utils.dart';

/// How [MathFormulaWidget] should lay out [content].
enum MathContentLayout {
  auto,
  singleLineFormula,
  formulaBlock,
  prose,
}

/// Renders hybrid math + Bengali/English content.
class MathFormulaWidget extends StatelessWidget {
  final String content;
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final MathContentLayout layout;
  final EdgeInsetsGeometry formulaPadding;

  const MathFormulaWidget({
    super.key,
    required this.content,
    this.textStyle,
    this.textAlign = TextAlign.start,
    this.layout = MathContentLayout.auto,
    this.formulaPadding = const EdgeInsets.symmetric(vertical: 8),
  });

  TextStyle get _baseStyle => textStyle ??
      const TextStyle(
        fontSize: 14,
        color: SColor.textPrimary,
        height: 1.5,
      );

  bool _useMathTex(String text) {
    switch (layout) {
      case MathContentLayout.prose:
        return MathContentUtils.shouldUseMathTex(text);
      case MathContentLayout.singleLineFormula:
      case MathContentLayout.formulaBlock:
        return text.trim().isNotEmpty;
      case MathContentLayout.auto:
        return MathContentUtils.shouldUseMathTex(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    switch (layout) {
      case MathContentLayout.formulaBlock:
        return _buildFormulaBlock(trimmed);
      case MathContentLayout.singleLineFormula:
        return _buildHybridRow(trimmed);
      case MathContentLayout.prose:
        return _buildContent(trimmed, forceProse: true);
      case MathContentLayout.auto:
        if (trimmed.contains('\n')) {
          return _buildFormulaBlock(trimmed);
        }
        return _buildContent(trimmed, forceProse: false);
    }
  }

  Widget _buildFormulaBlock(String text) {
    final lines = MathContentUtils.splitLines(text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final line in lines) ...[
          if (line.trim().isEmpty)
            const SizedBox(height: 8)
          else if (MathContentUtils.isFormulaLine(line))
            Padding(
              padding: formulaPadding,
              child: _HybridMathRow(
                rawText: line.trim(),
                style: _baseStyle,
                textAlign: textAlign,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: _buildProse(line),
            ),
        ],
      ],
    );
  }

  Widget _buildContent(String text, {required bool forceProse}) {
    if (!forceProse && _useMathTex(text)) {
      return _buildHybridRow(text);
    }
    if (MathContentUtils.isFormulaLine(text)) {
      return _buildHybridRow(text);
    }
    return _buildProse(text);
  }

  Widget _buildProse(String text) {
    return MathContentUtils.buildProseText(
      text: text,
      style: _baseStyle,
      textAlign: textAlign,
      softWrap: true,
    );
  }

  Widget _buildHybridRow(String text) {
    return Padding(
      padding: formulaPadding,
      child: _HybridMathRow(
        rawText: text,
        style: _baseStyle,
        textAlign: textAlign,
      ),
    );
  }
}

/// Inline math + Bengali using [Text.rich] so Indic shaping stays intact.
class _HybridMathRow extends StatelessWidget {
  final String rawText;
  final TextStyle style;
  final TextAlign textAlign;

  const _HybridMathRow({
    required this.rawText,
    required this.style,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final segments = MathContentUtils.parseHybridContent(rawText);

    if (segments.isEmpty) return const SizedBox.shrink();

    // A unified Math.tex document is not safely wrappable when it contains
    // Bengali text. Render mixed Bengali/math content as separate segments so
    // the formula card can wrap without clipping or overlapping text.
    final unified = MathContentUtils.containsBanglaLetters(rawText)
        ? null
        : MathContentUtils.tryComposeUnifiedHybridLatex(rawText);
    if (unified != null) {
      final prepared = MathContentUtils.prepareLatexForRender(unified);
      if (prepared.isNotEmpty) {
        final texStyle = MathContentUtils.mathTexStyle(style);
        return Math.tex(
          prepared,
          textStyle: texStyle,
          mathStyle: MathStyle.text,
          onErrorFallback: (_) => _buildSplitHybridRow(segments),
        );
      }
    }

    return _buildSplitHybridRow(segments);
  }

  Widget _buildSplitHybridRow(List<MathContentSegment> segments) {
    if (segments.length == 1 && !segments.first.isMath) {
      return MathContentUtils.buildProseText(
        text: segments.first.content,
        style: MathContentUtils.resolveTextStyle(style, segments.first.content),
        textAlign: textAlign,
        softWrap: true,
      );
    }

    if (segments.length == 1 && segments.first.isMath) {
      return _buildMathSegment(segments.first.content);
    }

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (var i = 0; i < segments.length; i++) ...[
            if (segments[i].isMath)
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _buildMathSegment(segments[i].content),
                ),
              )
            else
              TextSpan(
                text: i > 0 && segments[i - 1].isMath
                    ? MathContentUtils.proseAfterMathSpacing(
                        segments[i - 1].content,
                        segments[i].content,
                      )
                    : segments[i].content,
                style: MathContentUtils.resolveTextStyle(
                  style,
                  segments[i].content,
                ),
              ),
          ],
        ],
      ),
      textAlign: textAlign,
      softWrap: true,
    );
  }

  Widget _buildMathSegment(String latex) {
    if (latex.contains(r'\text{') ||
        latex.contains(r'\textbf{') ||
        latex.contains(r'\mathrm{')) {
      final split = MathContentUtils.parseHybridContent(latex);
      if (split.length > 1 || (split.isNotEmpty && !split.first.isMath)) {
        return _HybridMathRow(
          rawText: latex,
          style: style,
          textAlign: textAlign,
        );
      }
    }

    if (MathContentUtils.containsBanglaLetters(latex)) {
      return MathContentUtils.buildProseText(
        text: latex,
        style: style,
        softWrap: true,
      );
    }

    final prepared = MathContentUtils.prepareLatexForRender(latex);
    if (prepared.isEmpty) return const SizedBox.shrink();

    final texStyle = MathContentUtils.mathTexStyle(style);

    return Math.tex(
      prepared,
      textStyle: texStyle,
      mathStyle: MathStyle.text,
      onErrorFallback: (_) {
        final fallback = MathContentUtils.parseHybridContent(latex);
        if (fallback.length > 1 ||
            (fallback.isNotEmpty && !fallback.first.isMath)) {
          return _HybridMathRow(
            rawText: latex,
            style: style,
            textAlign: textAlign,
          );
        }
        return Text(
          MathContentUtils.latexToPlainText(prepared),
          softWrap: true,
          style: texStyle,
        );
      },
    );
  }
}
