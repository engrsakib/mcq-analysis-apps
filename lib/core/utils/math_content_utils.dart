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

  /// Bengali letters / punctuation — excludes Bengali digits (০–৯), which are math.
  static bool containsBanglaLetters(String text) {
    for (final codeUnit in text.runes) {
      if (codeUnit >= 0x0980 && codeUnit <= 0x09FF) {
        if (codeUnit < 0x09E6 || codeUnit > 0x09EF) {
          return true;
        }
      }
    }
    return false;
  }

  static final RegExp _latinPattern = RegExp(r'[A-Za-z]');

  /// True when a line contains both Bengali and Latin letters (e.g. mixed titles).
  static bool hasMixedScripts(String text) =>
      containsBangla(text) && _latinPattern.hasMatch(text);

  static final RegExp _fillInBlankPattern = RegExp(r'_{2,}');

  /// Fill-in-the-blank markers such as `___` (not LaTeX subscripts like `x_2`).
  static bool containsFillInBlankMarkers(String text) =>
      _fillInBlankPattern.hasMatch(text);

  static bool _hasExplicitLatex(String trimmed) {
    if (_latexCommandPattern.hasMatch(trimmed) ||
        _latexDelimiterPattern.hasMatch(trimmed)) {
      return true;
    }

    if (trimmed.contains('√') || trimmed.contains('∛') || trimmed.contains('∜')) {
      return true;
    }

    if (trimmed.contains('^')) return true;

    // Subscript underscore (e.g. x_2), not fill-in-blank runs (___).
    return RegExp(r'(?<!_)_(?!_)\w').hasMatch(trimmed);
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
    final trimmed = normalizeMathInput(line.trim());
    if (trimmed.isEmpty) return false;
    return _hasExplicitLatex(trimmed) || _isEquationHeuristic(trimmed);
  }

  /// Converts Bengali numerals and unicode roots to LaTeX-friendly ASCII math.
  static String normalizeMathInput(String input) {
    var value = normalizeBanglaDigitsToAscii(input);
    value = _normalizeUnicodeRootNotation(value);
    return value;
  }

  static String normalizeBanglaDigitsToAscii(String text) {
    final buffer = StringBuffer();
    for (final codeUnit in text.runes) {
      if (codeUnit >= 0x09E6 && codeUnit <= 0x09EF) {
        buffer.writeCharCode(0x30 + (codeUnit - 0x09E6));
      } else {
        buffer.writeCharCode(codeUnit);
      }
    }
    return buffer.toString();
  }

  static String _normalizeUnicodeRootNotation(String text) {
    var value = text;

    value = value.replaceAllMapped(
      RegExp(r'[√∛∜]\s*\[([^\]]+)\]\s*\{([^}]*)\}'),
      (match) {
        final index = match.group(1)!.trim();
        final body = match.group(2)!.trim();
        final root = match.group(0)!.trimLeft()[0];
        if (root == '∛') {
          return r'\sqrt[3]{' + body + '}';
        }
        if (root == '∜') {
          return r'\sqrt[4]{' + body + '}';
        }
        return r'\sqrt[' + index + ']{' + body + '}';
      },
    );

    value = value.replaceAllMapped(
      RegExp(r'[√∛∜]\s*\{([^}]*)\}'),
      (match) {
        final body = match.group(1)!.trim();
        final root = match.group(0)!.trimLeft()[0];
        if (root == '∛') return r'\sqrt[3]{' + body + '}';
        if (root == '∜') return r'\sqrt[4]{' + body + '}';
        return r'\sqrt{' + body + '}';
      },
    );

    value = value.replaceAllMapped(
      RegExp(r'[√∛∜]\s*([0-9]+)'),
      (match) {
        final body = match.group(1)!;
        final root = match.group(0)!.trimLeft()[0];
        if (root == '∛') return r'\sqrt[3]{' + body + '}';
        if (root == '∜') return r'\sqrt[4]{' + body + '}';
        return r'\sqrt{' + body + '}';
      },
    );

    return value;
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

  /// Collapses CMS typos like `হ ল ে` → `হলে` without touching word spaces.
  static String normalizeBanglaSpacing(String text) {
    return text.replaceAllMapped(
      RegExp(r'[\u0980-\u09FF\u200C\u200D](?:\s+[\u0980-\u09FF\u200C\u200D]){2,}'),
      (match) => match.group(0)!.replaceAll(RegExp(r'\s+'), ''),
    );
  }

  /// Splits hybrid strings into [Math.tex] segments and Flutter [Text] segments.
  static List<MathContentSegment> parseHybridContent(String input) {
    var value = normalizeBanglaSpacing(
      normalizeMathInput(
        _standardizeInlineDelimiters(normalizeLatex(input)),
      ),
    );
    if (value.isEmpty) return [];

    value = value.replaceAll(r'\_', '_');
    if (value.isEmpty) return [];

    // Pure Bengali prose — render entirely as Flutter Text.
    if (containsBanglaLetters(value) && !_hasExplicitLatex(value)) {
      return [MathContentSegment(isMath: false, content: value)];
    }

    // LaTeX with \text{…} (often Bengali) must be split — Math.tex cannot render it.
    if (_hasTextCommand(value)) {
      return coalesceDisplaySegments(_mergeAdjacentSegments(_parseMixedContent(value)));
    }

    // Pure LaTeX without Bengali letters — whole-line formulas only.
    if (!containsBanglaLetters(value) && _hasExplicitLatex(value)) {
      if (_hasInlineDelimitedLatex(value)) {
        return _parseMixedContent(value);
      }
      return [MathContentSegment(isMath: true, content: value)];
    }

    return _parseMixedContent(value);
  }

  static bool _hasTextCommand(String value) => _textCommandPattern.hasMatch(value);

  /// True when `$...$` / `\(...\)` appears with prose before or after it.
  static bool _hasInlineDelimitedLatex(String value) {
    final trimmed = value.trim();
    for (final match in _latexDelimiterPattern.allMatches(trimmed)) {
      final before = trimmed.substring(0, match.start).trim();
      final after = trimmed.substring(match.end).trim();
      if (_containsProseWord(before) || _containsProseWord(after)) {
        return true;
      }
    }
    return false;
  }

  static bool _containsProseWord(String text) {
    if (text.trim().isEmpty) return false;
    return RegExp(r'[A-Za-z\u0980-\u09FF]{2,}').hasMatch(text);
  }

  /// Converts `\(...\)` inline delimiters to `$...$` for the mixed parser.
  static String _standardizeInlineDelimiters(String value) {
    return value.replaceAllMapped(
      RegExp(r'\\\(([^)]*?)\\\)'),
      (match) => '\$${match.group(1)?.trim() ?? ''}\$',
    );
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
            !containsBanglaLetters(chunk) &&
            RegExp(r'[a-zA-Z\d^_\\]').hasMatch(chunk);
        _appendSegment(segments, isMath, chunk);
      }
      cursor = end;
    }

    return coalesceDisplaySegments(_mergeAdjacentSegments(segments));
  }

  /// Merges consecutive text segments for a single shaping run; keeps math separate.
  static List<MathContentSegment> coalesceDisplaySegments(
    List<MathContentSegment> segments,
  ) {
    if (segments.length < 2) return segments;

    final merged = <MathContentSegment>[segments.first];
    for (var i = 1; i < segments.length; i++) {
      final current = segments[i];
      final previous = merged.last;
      if (!previous.isMath && !current.isMath) {
        merged[merged.length - 1] = MathContentSegment(
          isMath: false,
          content: _joinTextSegmentContents(previous.content, current.content),
        );
      } else {
        merged.add(current);
      }
    }
    return merged;
  }

  static String _joinTextSegmentContents(String left, String right) {
    if (left.isEmpty) return right;
    if (right.isEmpty) return left;

    if (left.endsWith(' ') || right.startsWith(' ')) {
      return '$left$right';
    }

    final leftEndsBangla = containsBangla(left);
    final rightStartsBangla = containsBangla(right);
    if (leftEndsBangla && rightStartsBangla) {
      // Glue single-letter CMS fragments (হ + ল); keep normal word spaces.
      if (left.runes.length == 1 || right.runes.length == 1) {
        return '$left$right';
      }
      return '$left $right';
    }

    final last = left[left.length - 1];
    final first = right[0];
    if (',.;:!?)]}'.contains(last) || '([{'.contains(first)) {
      return '$left$right';
    }

    return '$left $right';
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
          content: previous.isMath
              ? '${previous.content} ${current.content}'.trim()
              : _joinTextSegmentContents(previous.content, current.content),
        );
      } else {
        merged.add(current);
      }
    }
    return merged;
  }

  static int _readBanglaRunEnd(String value, int start) {
    var i = start;
    while (i < value.length) {
      final ch = value[i];
      if (_banglaPattern.hasMatch(ch) || ch == '\u200c' || ch == '\u200d') {
        i++;
        continue;
      }
      if (ch == ' ' &&
          i + 1 < value.length &&
          _banglaPattern.hasMatch(value[i + 1]) &&
          i > start) {
        i++;
        continue;
      }
      break;
    }

    while (i < value.length && ',.;:?!।'.contains(value[i])) {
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

  static bool _isProseTextCommandAt(String value, int index) {
    if (index >= value.length || value[index] != r'\') return false;
    const commands = ['text{', 'textbf{', 'mathrm{', 'mathit{'];
    final tail = value.substring(index + 1).toLowerCase();
    return commands.any(tail.startsWith);
  }

  static int _readLatexExpressionEnd(String value, int start) {
    var i = start;
    while (i < value.length) {
      if (_isProseTextCommandAt(value, i)) {
        break;
      }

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
    var value = normalizeMathInput(normalizeLatex(input));
    if (value.isEmpty) return value;

    value = value.replaceAll(RegExp(r'^[,;:\s]+|[,;:\s]+$'), '').trim();

    value = value
        .replaceAll(r'\_', ' ')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .trim();

    value = value.replaceAllMapped(
      RegExp(
        r'\\(sin|cos|tan|cot|sec|csc|log|ln|exp|deg|arcsin|arccos|arctan)(?=\d)',
        caseSensitive: false,
      ),
      (match) => '\\${match.group(1)!} ',
    );

    return value
        .replaceAll('×', r'\times')
        .replaceAll('÷', r'\div')
        .replaceAll('≠', r'\neq')
        .replaceAll('≤', r'\leq')
        .replaceAll('≥', r'\geq')
        .replaceAll('±', r'\pm')
        .replaceAll('∞', r'\infty')
        .replaceAll('∂', r'\partial')
        .replaceAll('∇', r'\nabla')
        .replaceAll('√', r'\sqrt')
        .replaceAll('→', r'\rightarrow')
        .replaceAll('←', r'\leftarrow')
        .replaceAll('⇒', r'\Rightarrow')
        .replaceAll('≈', r'\approx')
        .replaceAll('≡', r'\equiv');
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

  /// Splits prose around fill-in-blank underscore runs, preserving blank tokens.
  static List<String> splitPreservingFillInBlanks(String text) {
    if (!containsFillInBlankMarkers(text)) return [text];

    final parts = <String>[];
    var last = 0;
    for (final match in _fillInBlankPattern.allMatches(text)) {
      if (match.start > last) {
        parts.add(text.substring(last, match.start));
      }
      parts.add(match.group(0)!);
      last = match.end;
    }
    if (last < text.length) {
      parts.add(text.substring(last));
    }
    return parts;
  }

  /// Renders prose with visible underline styling for `___` blank markers.
  static Widget buildProseText({
    required String text,
    required TextStyle style,
    TextAlign textAlign = TextAlign.start,
    bool softWrap = true,
    int? maxLines,
  }) {
    final normalized = normalizeBanglaSpacing(text);
    final resolvedBase = resolveTextStyle(style, normalized);

    if (!containsFillInBlankMarkers(normalized)) {
      return Text(
        normalized,
        style: resolvedBase,
        textAlign: textAlign,
        softWrap: softWrap,
        maxLines: maxLines,
      );
    }

    return Text.rich(
      TextSpan(
        children: splitPreservingFillInBlanks(normalized).map((part) {
          if (_fillInBlankPattern.hasMatch(part)) {
            return TextSpan(
              text: part,
              style: resolvedBase.copyWith(
                letterSpacing: 0.5,
                decoration: TextDecoration.underline,
                decorationThickness: 2.5,
                decorationColor: resolvedBase.color,
              ),
            );
          }

          return TextSpan(
            text: part,
            style: resolveTextStyle(resolvedBase, part),
          );
        }).toList(),
      ),
      textAlign: textAlign,
      softWrap: softWrap,
      maxLines: maxLines,
    );
  }

  static List<String> splitLines(String content) {
    return content.split('\n').map((l) => l.trimRight()).toList();
  }

  static String normalizeUnicodeFormula(String text) {
    return text.replaceAll(r'\_', '_').trim();
  }

  /// Converts LaTeX / hybrid math content into readable plain text for PDF export.
  static String latexToPlainText(String input) {
    if (input.trim().isEmpty) return '';

    final segments = parseHybridContent(input);
    if (segments.isEmpty) {
      return _plainTextFromLatex(input);
    }

    return segments
        .map((segment) {
          if (segment.isMath) {
            return _plainTextFromLatex(segment.content);
          }
          return segment.content;
        })
        .join('')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _plainTextFromLatex(String input) {
    var text = normalizeLatex(input);

    final replacements = <String, String>{
      r'\times': '×',
      r'\div': '÷',
      r'\pm': '±',
      r'\mp': '∓',
      r'\cdot': '·',
      r'\leq': '≤',
      r'\geq': '≥',
      r'\neq': '≠',
      r'\infty': '∞',
      r'\partial': '∂',
      r'\nabla': '∇',
      r'\alpha': 'α',
      r'\beta': 'β',
      r'\gamma': 'γ',
      r'\delta': 'δ',
      r'\theta': 'θ',
      r'\pi': 'π',
      r'\sigma': 'σ',
      r'\omega': 'ω',
      r'\rightarrow': '→',
      r'\leftarrow': '←',
      r'\Rightarrow': '⇒',
      r'\Leftarrow': '⇐',
      r'\approx': '≈',
      r'\equiv': '≡',
      r'\sqrt': '√',
      r'\frac': '/',
      r'\left': '',
      r'\right': '',
      r'\text': '',
      r'\mathrm': '',
      r'\mathbf': '',
      r'\mathit': '',
    };

    replacements.forEach((key, value) {
      text = text.replaceAll(key, value);
    });

    text = text.replaceAllMapped(
      RegExp(r'\^\{([^}]*)\}'),
      (match) => '^(${match.group(1)})',
    );
    text = text.replaceAllMapped(
      RegExp(r'_\{([^}]*)\}'),
      (match) => '_(${match.group(1)})',
    );
    text = text.replaceAllMapped(
      RegExp(r'\^\s*(\w)'),
      (match) => '^${match.group(1)}',
    );
    text = text.replaceAllMapped(
      RegExp(r'_\s*(\w)'),
      (match) => '_${match.group(1)}',
    );

    text = text
        .replaceAll(RegExp(r'\\[a-zA-Z]+'), '')
        .replaceAll('{', '')
        .replaceAll('}', '')
        .replaceAll(r'\', '')
        .replaceAll(r'$', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return text;
  }
}
