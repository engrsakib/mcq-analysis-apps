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

    if (RegExp(r'[\u00B2\u00B3\u00B9\u2070-\u207F\u2080-\u209F]').hasMatch(trimmed)) {
      return true;
    }

    // Subscript underscore (e.g. x_2), not fill-in-blank runs (___).
    return RegExp(r'(?<!_)_(?!_)\w').hasMatch(trimmed);
  }

  static bool _isEquationHeuristic(String trimmed) {
    final hasEquals = trimmed.contains('=');
    final hasOperator = _mathOperatorPattern.hasMatch(trimmed);

    // A normal English sentence may contain a dash or hyphen. Do not send
    // multi-word prose to Math.tex, because math mode removes word spacing.
    if (!hasEquals &&
        !containsBangla(trimmed) &&
        trimmed.split(RegExp(r'\s+')).length > 4) {
      return false;
    }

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

  /// Prose-safe: ZWSP/BOM only (preserve Bengali ZWNJ U+200C).
  static String stripProseInvisibleChars(String text) {
    return text.replaceAll(RegExp(r'[\u200B\uFEFF]'), '');
  }

  /// Math segments: also strip ZWJ (U+200D) that breaks Math.tex tokenization.
  static String stripMathInvisibleChars(String text) {
    return text.replaceAll(RegExp(r'[\u200B\u200D\uFEFF]'), '');
  }

  /// CMS unicode scripts (x², a₁) → `^` / `_` (preserves `\\text{}` blocks).
  static String normalizeUnicodeMathScripts(String input) {
    final buffer = StringBuffer();
    var i = 0;
    while (i < input.length) {
      if (input.startsWith(r'\text{', i)) {
        final openBrace = i + 5;
        if (openBrace < input.length && input[openBrace] == '{') {
          final close = _findMatchingBrace(input, openBrace);
          buffer.write(input.substring(i, close + 1));
          i = close + 1;
          continue;
        }
      }

      final ch = input[i];
      final code = ch.codeUnitAt(0);
      final prev = buffer.isEmpty ? '' : buffer.toString()[buffer.length - 1];
      final prevIsBase = RegExp(r'[a-zA-Z0-9)\}]').hasMatch(prev);

      if (prevIsBase) {
        final sup = _mapSuperscriptChar(code);
        if (sup != null) {
          buffer.write(sup.length > 1 ? '^${sup}' : '^$sup');
          i += 1;
          continue;
        }
        final sub = _mapSubscriptChar(code);
        if (sub != null) {
          buffer.write(sub.length > 1 ? '_$sub' : '_$sub');
          i += 1;
          continue;
        }
      }

      if (ch == '\u2212' || ch == '\u2013' || ch == '\u2014') {
        buffer.write('-');
        i += 1;
        continue;
      }

      buffer.write(ch);
      i += 1;
    }
    return buffer.toString();
  }

  /// CMS spaced superscripts (`x ^ { 2 }`) → `x^{2}` (math segments only).
  static String normalizeSpacedMathSuperscripts(String input) {
    var s = input;
    String prev;
    do {
      prev = s;
      s = s.replaceAllMapped(
        RegExp(r'([a-zA-Z0-9)\}])\s*\^\s*\{\s*([^}]+?)\s*\}'),
        (m) => '${m[1]}^{${m[2]!.trim()}}',
      );
      s = s.replaceAllMapped(
        RegExp(r'([a-zA-Z0-9)\}])\s*\^\s*([0-9a-zA-Z])'),
        (m) => '${m[1]}^${m[2]}',
      );
    } while (s != prev);
    return s;
  }

  static String? _mapSuperscriptChar(int code) {
    const map = <int, String>{
      0x00B9: '1',
      0x00B2: '2',
      0x00B3: '3',
      0x2070: '0',
      0x2074: '4',
      0x2075: '5',
      0x2076: '6',
      0x2077: '7',
      0x2078: '8',
      0x2079: '9',
      0x207A: '+',
      0x207B: '-',
      0x207E: '=',
    };
    if (map.containsKey(code)) return map[code];
    if (code >= 0x2070 && code <= 0x2079) {
      return code == 0x2070 ? '0' : '${code - 0x2070}';
    }
    return null;
  }

  static String? _mapSubscriptChar(int code) {
    if (code >= 0x2080 && code <= 0x2089) return '${code - 0x2080}';
    if (code == 0x208A) return '+';
    if (code == 0x208B) return '-';
    if (code == 0x208E) return '=';
    return null;
  }

  /// Converts Bengali numerals and unicode roots to LaTeX-friendly ASCII math.
  static String normalizeMathInput(String input) {
    var value = normalizeSpacedMathSuperscripts(
      normalizeUnicodeMathScripts(
        stripMathInvisibleChars(normalizeBanglaDigitsToAscii(input)),
      ),
    );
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
    final parts = text.split(RegExp(r'(\s+)'));
    final output = StringBuffer();
    var index = 0;

    while (index < parts.length) {
      final part = parts[index];
      if (part.trim().isEmpty || !_isShortBanglaToken(part)) {
        output.write(part);
        index++;
        continue;
      }

      final run = <String>[part];
      var cursor = index;
      while (cursor + 2 < parts.length &&
          parts[cursor + 1].trim().isEmpty &&
          _isShortBanglaToken(parts[cursor + 2])) {
        run.add(parts[cursor + 2]);
        cursor += 2;
      }

      if (run.length >= 3) {
        output.write(run.join());
        index = cursor + 1;
      } else {
        output.write(part);
        index++;
      }
    }

    return output.toString();
  }

  static bool _isShortBanglaToken(String value) {
    // Only join single-code-point OCR fragments. Joining two-code-point
    // chunks can silently concatenate legitimate Bengali words.
    if (value.isEmpty || value.runes.length != 1) return false;
    return value.runes.every(
      (code) => (code >= 0x0980 && code <= 0x09FF) ||
          code == 0x200C ||
          code == 0x200D,
    );
  }

  /// Splits hybrid strings into [Math.tex] segments and Flutter [Text] segments.
  static List<MathContentSegment> parseHybridContent(String input) {
    // Preserve database prose exactly. Math normalization is applied later
    // to math segments only, never to the complete question string.
    var value = stripProseInvisibleChars(
      _standardizeInlineDelimiters(normalizeLatex(input)),
    );
    if (value.isEmpty) return [];

    value = value.replaceAll(r'\_', '_');
    if (value.isEmpty) return [];

    // Pure Bengali prose — render entirely as Flutter Text.
    if (containsBanglaLetters(value) && !_hasExplicitLatex(value)) {
      final hasLatin = RegExp(r'[a-zA-Z]').hasMatch(value);
      final hasEquationEquals = value.contains('=');
      if (!hasLatin || !hasEquationEquals) {
        return [MathContentSegment(isMath: false, content: value)];
      }
    }

    // LaTeX with \text{…} (often Bengali) must be split — Math.tex cannot render it.
    if (_hasTextCommand(value)) {
      return coalesceDisplaySegments(
        coalesceConsecutiveMathSegments(
          _mergeAdjacentSegments(_parseMixedContent(value)),
        ),
      );
    }

    // Pure LaTeX without Bengali letters — whole-line formulas only.
    if (!containsBanglaLetters(value) && _hasExplicitLatex(value)) {
      if (_hasInlineDelimitedLatex(value)) {
        return coalesceConsecutiveMathSegments(
          coalesceDisplaySegments(_mergeAdjacentSegments(_parseMixedContent(value))),
        );
      }
      return [MathContentSegment(isMath: true, content: value)];
    }

    return coalesceConsecutiveMathSegments(
      coalesceDisplaySegments(_mergeAdjacentSegments(_parseMixedContent(value))),
    );
  }

  /// Alternating math + Bengali prose → one `Math.tex` document.
  static String? tryComposeUnifiedHybridLatex(String raw) {
    final cleaned = stripProseInvisibleChars(raw.trim());
    if (cleaned.isEmpty || !containsBanglaLetters(cleaned)) return null;

    final segments = parseHybridContent(cleaned);
    if (segments.length < 2) return null;
    if (!segments.any((s) => s.isMath) || !segments.any((s) => !s.isMath)) {
      return null;
    }

    final buffer = StringBuffer();
    for (var i = 0; i < segments.length; i++) {
      final segment = segments[i];
      final next = i + 1 < segments.length ? segments[i + 1] : null;
      if (segment.isMath) {
        final prepared = prepareLatexForRender(segment.content);
        if (prepared.isEmpty) return null;
        buffer.write(prepared);
        if (next != null && !next.isMath) {
          buffer.write(r'\;');
        }
      } else {
        var text = segment.content.trim();
        if (text.isEmpty) continue;
        final prev = i > 0 ? segments[i - 1] : null;
        if (prev != null && prev.isMath && !text.startsWith(' ') && !text.startsWith('\u2009')) {
          text = ' $text';
        }
        if (next != null && next.isMath && !text.endsWith(' ')) {
          text = '$text ';
        }
        final escaped = text
            .replaceAll(r'\', r'\textbackslash{}')
            .replaceAll('}', r'\}');
        buffer.write('\\text{$escaped}');
        if (next != null && next.isMath) {
          buffer.write(r'\;');
        }
      }
    }

    final composed = buffer.toString().trim();
    return composed.isEmpty ? null : composed;
  }

  /// Thin space before Bengali when math and prose were abutted in the source.
  static String proseAfterMathSpacing(String math, String prose) {
    if (prose.isEmpty) return prose;
    if (prose.startsWith(' ') || prose.startsWith('\u2009')) return prose;

    final trimmedMath = math.trimRight();
    if (trimmedMath.isEmpty) return prose;

    final last = trimmedMath[trimmedMath.length - 1];
    if (RegExp(r'[\d)\}]').hasMatch(last) &&
        RegExp(r'[\u0980-\u09FF]').hasMatch(prose[0])) {
      return '\u2009$prose';
    }
    return prose;
  }

  static int _firstBanglaLetterIndex(String value) {
    for (var i = 0; i < value.length; i++) {
      final code = value.codeUnitAt(i);
      if (code >= 0x0980 && code <= 0x09FF) {
        if (code < 0x09E6 || code > 0x09EF) return i;
      }
    }
    return -1;
  }

  static bool _isInsideTextBlock(String value, int index) {
    var i = 0;
    while (i < value.length) {
      if (value.startsWith(r'\text{', i)) {
        final openBrace = i + 5;
        if (openBrace < value.length && value[openBrace] == '{') {
          final close = _findMatchingBrace(value, openBrace);
          if (index >= i && index <= close) return true;
          i = close + 1;
          continue;
        }
      }
      i++;
    }
    return false;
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
        final isMath = !containsBanglaLetters(chunk) &&
            RegExp(r'[a-zA-Z]').hasMatch(chunk) &&
            (_hasExplicitLatex(chunk) || _isEquationHeuristic(chunk)) &&
            RegExp(r'[a-zA-Z\d^_\\=+\-×÷*/^()]').hasMatch(chunk);
        _appendSegment(segments, isMath, chunk);
      }
      cursor = end;
    }

    return coalesceConsecutiveMathSegments(
      coalesceDisplaySegments(_mergeAdjacentSegments(segments)),
    );
  }

  /// Merges consecutive [Math.tex] chunks without injecting gaps at operators.
  static List<MathContentSegment> coalesceConsecutiveMathSegments(
    List<MathContentSegment> segments,
  ) {
    if (segments.length < 2) return segments;

    final merged = <MathContentSegment>[segments.first];
    for (var i = 1; i < segments.length; i++) {
      final current = segments[i];
      final previous = merged.last;
      if (previous.isMath && current.isMath) {
        merged[merged.length - 1] = MathContentSegment(
          isMath: true,
          content: _joinMathSegmentContents(previous.content, current.content),
        );
      } else {
        merged.add(current);
      }
    }
    return merged;
  }

  static String _joinMathSegmentContents(String left, String right) {
    if (left.isEmpty) return right;
    if (right.isEmpty) return left;

    var r = right.trimLeft();
    r = r.replaceFirst(RegExp(r'^-\s+'), '-');
    r = r.replaceFirst(RegExp(r'^\+\s+'), '+');

    if (left.endsWith(' ') || r.startsWith(' ')) {
      return '$left$r';
    }

    final leftLast = left[left.length - 1];
    final rightFirst = r[0];
    if ('+-*/^=≠≤≥<>('.contains(leftLast) ||
        '+-*/^=)('.contains(rightFirst)) {
      return '$left$r';
    }
    if (RegExp(r'[\d\}\)]').hasMatch(leftLast) &&
        RegExp(r'[\-+*/^=(\d]').hasMatch(rightFirst)) {
      return '$left$r';
    }
    return '$left $r';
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
              ? _joinMathSegmentContents(previous.content, current.content)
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
    var value = stripMathInvisibleChars(
      normalizeMathInput(normalizeLatex(input)),
    );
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
    // Prose must retain the spaces authored in the database.
    final normalized = stripProseInvisibleChars(text);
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
