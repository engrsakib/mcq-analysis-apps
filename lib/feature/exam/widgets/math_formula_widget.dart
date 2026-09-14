import 'dart:ui' show PointerDeviceKind;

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
          else if (MathContentUtils.isFormulaLine(line) ||
              layout == MathContentLayout.formulaBlock)
            Padding(
              padding: formulaPadding,
              child: _HybridMathRow(rawText: line.trim(), style: _baseStyle),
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
      child: _HybridMathRow(rawText: text, style: _baseStyle),
    );
  }
}

/// Renders parsed chunks: [Math.tex] for math, [Text] + SolaimanLipi for Bengali.
class _HybridMathRow extends StatelessWidget {
  final String rawText;
  final TextStyle style;

  const _HybridMathRow({
    required this.rawText,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final segments = MathContentUtils.parseHybridContent(rawText);

    if (segments.isEmpty) return const SizedBox.shrink();

    if (segments.length == 1 && !segments.first.isMath) {
      return _horizontalText(
        context,
        segments.first.content,
        MathContentUtils.resolveTextStyle(style, segments.first.content),
      );
    }

    if (segments.length == 1 && segments.first.isMath) {
      return _horizontalMath(context, segments.first.content);
    }

    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: true,
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        },
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < segments.length; i++) ...[
              if (i > 0) SizedBox(width: 6),
              _buildSegment(context, segments[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSegment(BuildContext context, MathContentSegment segment) {
    if (segment.isMath) {
      return _buildMathSegment(segment.content);
    }
    return MathContentUtils.buildProseText(
      text: segment.content,
      style: style,
      softWrap: false,
      maxLines: 1,
    );
  }

  Widget _buildMathSegment(String latex) {
    final prepared = MathContentUtils.prepareLatexForRender(latex);
    final texStyle = MathContentUtils.mathTexStyle(style);

    return Math.tex(
      prepared,
      textStyle: texStyle,
      mathStyle: MathStyle.text,
      onErrorFallback: (_) => Text(
        prepared,
        softWrap: false,
        maxLines: 1,
        style: texStyle,
      ),
    );
  }

  Widget _horizontalMath(BuildContext context, String latex) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: true,
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        },
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        child: _buildMathSegment(latex),
      ),
    );
  }

  Widget _horizontalText(BuildContext context, String text, TextStyle textStyle) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: true,
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        },
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        child: MathContentUtils.buildProseText(
          text: text,
          style: textStyle,
          softWrap: false,
          maxLines: 1,
        ),
      ),
    );
  }
}
