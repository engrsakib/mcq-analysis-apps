import 'package:flutter_html/flutter_html.dart';
import 'package:flutter/material.dart';

final _htmlTagPattern = RegExp(r'<[^>]+>');

bool looksLikeHtml(String? text) {
  if (text == null || text.trim().isEmpty) return false;
  return _htmlTagPattern.hasMatch(text);
}

/// Plain text for system notification tray when HTML slips through.
String stripHtmlToPlainText(String input) {
  if (input.trim().isEmpty) return input;

  var text = input
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</div>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'");

  final lines = text
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r'\s+'), ' ').trim())
      .where((line) => line.isNotEmpty);

  return lines.join('\n').trim();
}

/// In-app notification body: HTML when present, otherwise plain text.
class NotificationRichBody extends StatelessWidget {
  const NotificationRichBody({
    super.key,
    required this.htmlOrText,
    this.textStyle,
    this.maxLines,
    this.overflow,
  });

  final String htmlOrText;
  final TextStyle? textStyle;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final content = htmlOrText.trim();
    if (content.isEmpty) {
      return const SizedBox.shrink();
    }

    if (!looksLikeHtml(content)) {
      return Text(
        content,
        style: textStyle,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    return Html(
      data: content,
      shrinkWrap: true,
      style: {
        'body': Style(
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          fontSize: FontSize(textStyle?.fontSize ?? 14),
          lineHeight: LineHeight(textStyle?.height ?? 1.4),
          color: textStyle?.color,
          fontWeight: textStyle?.fontWeight,
        ),
        'p': Style(margin: Margins.only(bottom: 6)),
        'strong': Style(fontWeight: FontWeight.w700),
      },
    );
  }
}
