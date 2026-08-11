import 'package:flutter/material.dart';

/// A parsed segment of hybrid math / text content.
class MathContentSegment {
  final bool isMath;
  final String content;

  const MathContentSegment({
    required this.isMath,
    required this.content,
  });
}

/// Utilities for preparing and classifying mathematical / LaTeX content.
class MathContentUtils {
  MathContentUtils._();

  static const String banglaFontFamily = 'SolaimanLipi';

  static final RegExp _banglaPattern = RegExp(r'[\u0980-\u09FF]');

  static final RegExp _latexCommandPattern = RegExp(
    r'\\(?:frac|sqrt|sum|int|prod|lim|left|right|text|textbf|mathbf|mathrm|mathit|'
    r'alpha|beta|gamma|delta|theta|pi|sigma|omega|times|div|pm|mp|cdot|leq|geq|neq|'
    r'infty|partial|nabla|overline|underline|vec|hat|bar|[a-zA-Z]+)',
  );

  static final RegExp _latexDelimiterPattern = RegExp(
    r'(\$\$[^$]+\$\$|\$[^$\n]+\$|\\\([^)]*\\\)|\\\[[^\]]*\\\])',
  );

  static final RegExp _mathOperatorPattern = RegExp(r'[+\-×÷*/^=≠≤≥<>]');

  static final RegExp _textCommandPattern = RegExp(
    r'\\text\{((?:[^{}]|\\{|\\}|[^}])*)\}',
  );

  static bool containsBangla(String text) => _banglaPattern.hasMatch(text);

  static bool _hasExplicitLatex(String trimmed) {
    return _latexCommandPattern.hasMatch(trimmed) ||
        _latexDelimiterPattern.hasMatch(trimmed) ||
        RegExp(r'[\^_]').hasMatch(trimmed);
  }

  static bool _isEquationHeuristic(String trimmed) {
    final hasEquals = trimmed.contains('=');
    final hasOperator = _mathOperatorPattern.hasMatch(trimmed);

    if (hasEquals && (hasOperator || containsBangla(trimmed))) return true;

    if (hasOperator &&
        !trimmed.contains('. ') &&
        trimmed.length <= 160 &&
        RegExp(r'[\d=a-zA-Z\u0980-\u09FF+\-×÷*/^()]').hasMatch(trimmed)) {
      return trimmed.split(RegExp(r'\s+')).length <= 14;
    }

    return false;
  }

  static bool shouldUseMathTex(String text) => isFormulaLine(text);

  static bool isLatexSyntax(String text) => shouldUseMathTex(text);

  static bool isFormulaLine(String line) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) return false;
    return _hasExplicitLatex(trimmed) || _isEquationHeuristic(trimmed);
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

  /// Splits hybrid strings into [Math.tex] segments and Flutter [Text] segments.
  static List<MathContentSegment> parseHybridContent(String input) {
    var value = normalizeLatex(input);
    if (value.isEmpty) return [];

    value = value.replaceAll(r'\_', ' ').replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    if (value.isEmpty) return [];

    // Pure Bengali / Unicode equation — render entirely as Flutter Text.
    if (containsBangla(value) && !_hasExplicitLatex(value)) {
      return [MathContentSegment(isMath: false, content: value)];
    }

    // Pure LaTeX without Bengali.
    if (!containsBangla(value) && _hasExplicitLatex(value)) {
      return [MathContentSegment(isMath: true, content: value)];
    }

    return _parseMixedContent(value);
  }

  static List<MathContentSegment> _parseMixedContent(String value) {
    final segments = <MathContentSegment>[];
    var cursor = 0;

    while (cursor < value.length) {
      final textMatch = _textCommandPattern.matchAsPrefix(value, cursor);
      if (textMatch != null) {
        _appendSegment(segments, false, _unescapeLatexText(textMatch.group(1)!));
        cursor = textMatch.end;
        continue;
      }

      if (value[cursor] == r'\') {
        final mathEnd = _readLatexExpressionEnd(value, cursor);
        _appendSegment(segments, true, value.substring(cursor, mathEnd).trim());
        cursor = mathEnd;
        continue;
      }

      if (_banglaPattern.hasMatch(value[cursor])) {
        final end = _readBanglaRunEnd(value, cursor);
        _appendSegment(segments, false, value.substring(cursor, end).trim());
        cursor = end;
        continue;
      }

      if (value[cursor] == r'$') {
        final end = value.indexOf(r'$', cursor + 1);
        if (end != -1) {
          _appendSegment(segments, true, value.substring(cursor + 1, end).trim());
          cursor = end + 1;
          continue;
        }
      }

      final end = _readPlainRunEnd(value, cursor);
      final chunk = value.substring(cursor, end).trim();
      if (chunk.isNotEmpty) {
        final isMath = _hasExplicitLatex(chunk) &&
            !containsBangla(chunk) &&
            RegExp(r'[a-zA-Z\d^_\\]').hasMatch(chunk);
        _appendSegment(segments, isMath, chunk);
      }
      cursor = end;
    }

    return _mergeAdjacentSegments(segments);
  }

  static void _appendSegment(
    List<MathContentSegment> segments,
    bool isMath,
    String content,
  ) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;
    segments.add(MathContentSegment(isMath: isMath, content: trimmed));
  }

  static List<MathContentSegment> _mergeAdjacentSegments(
    List<MathContentSegment> segments,
  ) {
    if (segments.length < 2) return segments;

    final merged = <MathContentSegment>[segments.first];
    for (var i = 1; i < segments.length; i++) {
      final current = segments[i];
      final previous = merged.last;
      if (previous.isMath == current.isMath) {
        merged[merged.length - 1] = MathContentSegment(
          isMath: previous.isMath,
          content: '${previous.content} ${current.content}'.trim(),
        );
      } else {
        merged.add(current);
      }
    }
    return merged;
  }

  static int _readBanglaRunEnd(String value, int start) {
    var i = start;
    while (i < value.length && _banglaPattern.hasMatch(value[i])) {
      i++;
    }
    return i;
  }

  static int _readPlainRunEnd(String value, int start) {
    var i = start;
    while (i < value.length &&
        value[i] != r'\' &&
        value[i] != r'$' &&
        !_banglaPattern.hasMatch(value[i])) {
      i++;
    }
    return i;
  }

  static int _readLatexExpressionEnd(String value, int start) {
    var i = start;
    while (i < value.length) {
      if (value[i] == r'\') {
        i += 2;
        while (i < value.length && RegExp(r'[a-zA-Z]').hasMatch(value[i])) {
          i++;
        }
        if (i < value.length && value[i] == '{') {
          i = _findMatchingBrace(value, i) + 1;
        }
        continue;
      }

      if (value[i] == '{') {
        i = _findMatchingBrace(value, i) + 1;
        continue;
      }

      if (_banglaPattern.hasMatch(value[i]) || value[i] == r'$') {
        break;
      }

      i++;
    }
    return i;
  }

  static int _findMatchingBrace(String value, int openIndex) {
    var depth = 0;
    for (var i = openIndex; i < value.length; i++) {
      if (value[i] == '{') depth++;
      if (value[i] == '}') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return value.length - 1;
  }

  static String _unescapeLatexText(String text) {
    return text
        .replaceAll(r'\{', '{')
        .replaceAll(r'\}', '}')
        .replaceAll(r'\#', '#')
        .replaceAll(r'\%', '%')
        .replaceAll(r'\&', '&')
        .replaceAll(r'\_', '_')
        .replaceAll(r'\textbackslash{}', r'\')
        .trim();
  }

  /// Prepares a pure math segment for [Math.tex] (never wraps Bengali).
  static String prepareLatexForRender(String input) {
    var value = normalizeLatex(input);
    if (value.isEmpty) return value;

    value = value
        .replaceAll(r'\_', ' ')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .trim();

    return value
        .replaceAll('×', r'\times')
        .replaceAll('÷', r'\div')
        .replaceAll('≠', r'\neq')
        .replaceAll('≤', r'\leq')
        .replaceAll('≥', r'\geq');
  }

  static TextStyle resolveTextStyle(TextStyle base, String content) {
    final style = base.copyWith(fontFamilyFallback: const [
      banglaFontFamily,
      'Roboto',
      'Arial',
    ]);

    if (containsBangla(content)) {
      return style.copyWith(fontFamily: banglaFontFamily);
    }
    return style;
  }

  static TextStyle mathTexStyle(TextStyle base) {
    return base.copyWith(
      fontFamily: null,
      height: 1.35,
    );
  }

  static List<String> splitLines(String content) {
    return content.split('\n').map((l) => l.trimRight()).toList();
  }

  static String normalizeUnicodeFormula(String text) {
    return text.replaceAll(r'\_', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
