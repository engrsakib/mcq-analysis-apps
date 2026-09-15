import 'dart:convert';

/// Normalizes MCQ option/answer text for consistent comparison.
String normalizeMcqText(String? value) => value?.trim() ?? '';

bool mcqAnswersMatch(String? userAnswer, String? correctAnswer) {
  return normalizeMcqText(userAnswer) == normalizeMcqText(correctAnswer);
}

bool isMcqAnswerEmpty(String? value) => normalizeMcqText(value).isEmpty;

class McqOptionContent {
  final String text;
  final String imageUrl;

  const McqOptionContent({this.text = '', this.imageUrl = ''});

  bool get hasImage => imageUrl.trim().isNotEmpty;
  bool get hasText => text.trim().isNotEmpty;
}

bool _looksLikeImageUrl(String value) {
  final text = value.toLowerCase();
  if (!(text.startsWith('http://') || text.startsWith('https://'))) {
    return false;
  }
  return text.contains('res.cloudinary.com') ||
      text.contains('.jpg') ||
      text.contains('.jpeg') ||
      text.contains('.png');
}

McqOptionContent parseMcqOption(dynamic value) {
  if (value == null) return const McqOptionContent();

  if (value is Map) {
    return McqOptionContent(
      text: value['text']?.toString().trim() ?? '',
      imageUrl:
          (value['image_url'] ?? value['imageUrl'])?.toString().trim() ?? '',
    );
  }

  final raw = value.toString().trim();
  if (raw.isEmpty) return const McqOptionContent();

  if (raw.startsWith('{')) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return parseMcqOption(decoded);
      }
    } catch (_) {}
  }

  if (_looksLikeImageUrl(raw)) {
    return McqOptionContent(imageUrl: raw);
  }

  return McqOptionContent(text: raw);
}

bool isMcqImageOption(String? value) => parseMcqOption(value).hasImage;

/// Display label for PDFs and fallbacks. Matching still uses the raw option string.
String mcqOptionDisplayText(dynamic value) {
  final content = parseMcqOption(value);
  if (content.hasText) return content.text;
  if (content.hasImage) return 'Image option';
  return normalizeMcqText(value?.toString());
}
