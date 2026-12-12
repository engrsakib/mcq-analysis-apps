import 'package:flutter/widgets.dart';

import 'math_formula_widget.dart';

/// Backward-compatible wrapper — delegates to [MathFormulaWidget].
class LatexContentWidget extends MathFormulaWidget {
  const LatexContentWidget({
    super.key,
    required super.content,
    super.textStyle,
    super.textAlign = TextAlign.start,
    super.layout = MathContentLayout.auto,
    super.formulaPadding,
  });
}
