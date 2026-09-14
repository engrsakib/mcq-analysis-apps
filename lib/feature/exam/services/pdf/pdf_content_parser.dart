import '../../../../core/utils/math_content_utils.dart';
import 'pdf_math_renderer.dart';

enum SegmentKind { prose, math }

class PdfContentSegment {
  final SegmentKind kind;
  final String raw;
  final String displayText;
  final bool needsImageFallback;

  const PdfContentSegment({
    required this.kind,
    required this.raw,
    required this.displayText,
    this.needsImageFallback = false,
  });
}

/// Parses exam content into prose / math segments for PDF rendering.
class PdfContentParser {
  PdfContentParser._();

  static List<PdfContentSegment> parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return const [];

    final hybrid = MathContentUtils.parseHybridContent(trimmed);
    if (hybrid.isEmpty) {
      if (MathContentUtils.isFormulaLine(trimmed)) {
        return [
          PdfContentSegment(
            kind: SegmentKind.math,
            raw: trimmed,
            displayText: trimmed,
            needsImageFallback: true,
          ),
        ];
      }

      final formatted = PdfMathRenderer.formatForPdf(trimmed);
      return [
        PdfContentSegment(
          kind: SegmentKind.prose,
          raw: trimmed,
          displayText: formatted.text,
          needsImageFallback: formatted.needsImageFallback,
        ),
      ];
    }

    return hybrid.map((segment) {
      if (segment.isMath) {
        return PdfContentSegment(
          kind: SegmentKind.math,
          raw: segment.content,
          displayText: segment.content,
          needsImageFallback: true,
        );
      }

      return PdfContentSegment(
        kind: SegmentKind.prose,
        raw: segment.content,
        displayText: segment.content,
      );
    }).toList();
  }

  static bool hasMathSegments(List<PdfContentSegment> segments) =>
      segments.any((s) => s.kind == SegmentKind.math);

  static bool needsAnyImageFallback(List<PdfContentSegment> segments) =>
      segments.any((s) => s.needsImageFallback);
}
