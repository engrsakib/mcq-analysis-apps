import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/core/utils/html_content.dart';

void main() {
  test('stripHtmlToPlainText removes tags and keeps text', () {
    const html =
        '<p><strong>MCQ Analysis App</strong> update 🚀</p><p>Second line</p>';
    final plain = stripHtmlToPlainText(html);
    expect(plain.contains('<'), isFalse);
    expect(plain.contains('MCQ Analysis App'), isTrue);
    expect(plain.contains('update'), isTrue);
    expect(plain.contains('Second line'), isTrue);
  });

  test('looksLikeHtml detects markup', () {
    expect(looksLikeHtml('<p>Hi</p>'), isTrue);
    expect(looksLikeHtml('Plain text'), isFalse);
  });
}
