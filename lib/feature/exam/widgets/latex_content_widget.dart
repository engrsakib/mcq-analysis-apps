import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// Renders plain text or LaTeX strings for exam questions and options.
class LatexContentWidget extends StatelessWidget {
  final String content;
  final TextStyle? textStyle;
  final TextAlign textAlign;

  const LatexContentWidget({
    super.key,
    required this.content,
    this.textStyle,
    this.textAlign = TextAlign.start,
  });

  static bool looksLikeLatex(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    return trimmed.contains(r'\') ||
        RegExp(r'[\^_]').hasMatch(trimmed) ||
        (trimmed.contains('{') && trimmed.contains('}')) ||
        trimmed.contains(r'$') ||
        trimmed.contains(r'\(') ||
        trimmed.contains(r'\[');
  }

  static String normalizeLatex(String input) {
    var value = input.trim();

    if (value.startsWith(r'\(') && value.endsWith(r'\)')) {
      value = value.substring(2, value.length - 2);
    } else if (value.startsWith(r'\[') && value.endsWith(r'\]')) {
      value = value.substring(2, value.length - 2);
    } else if (value.startsWith(r'$$') &&
        value.endsWith(r'$$') &&
        value.length > 4) {
      value = value.substring(2, value.length - 2);
    } else if (value.startsWith(r'$') &&
        value.endsWith(r'$') &&
        value.length > 2) {
      value = value.substring(1, value.length - 1);
    }

    return value.trim();
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    final style = textStyle ??
        const TextStyle(
          fontSize: 14,
          color: Colors.black87,
          height: 1.5,
        );

    if (!looksLikeLatex(trimmed)) {
      return Text(
        trimmed,
        style: style,
        textAlign: textAlign,
      );
    }

    final latex = normalizeLatex(trimmed);

    try {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Math.tex(
          latex,
          textStyle: style,
          mathStyle: MathStyle.text,
          onErrorFallback: (error) => Text(
            trimmed,
            style: style,
            textAlign: textAlign,
          ),
        ),
      );
    } catch (_) {
      return Text(
        trimmed,
        style: style,
        textAlign: textAlign,
      );
    }
  }
}
