import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../../../../core/utils/math_content_utils.dart';

/// Renders LaTeX via [Math.tex] off-screen and captures PNG bytes for PDF embed.
class PdfMathImageCapture {
  PdfMathImageCapture._();

  static final Map<String, Uint8List> _cache = {};

  static Future<Uint8List?> capture(
    String latex, {
    double maxWidth = 480,
  }) async {
    try {
      final key = latex.trim();
      if (key.isEmpty) return null;
      if (_cache.containsKey(key)) return _cache[key];

      WidgetsFlutterBinding.ensureInitialized();

      final prepared = MathContentUtils.prepareLatexForRender(latex);
      if (prepared.isEmpty) return null;

      final repaintBoundary = RenderRepaintBoundary();

      final views = ui.PlatformDispatcher.instance.views;
      if (views.isEmpty) return null;
      final view = views.first;

      final renderView = RenderView(
        view: view,
        child: RenderPositionedBox(
          alignment: Alignment.centerLeft,
          child: repaintBoundary,
        ),
        configuration: ViewConfiguration(
          physicalConstraints: BoxConstraints(maxWidth: maxWidth),
          logicalConstraints: BoxConstraints(maxWidth: maxWidth),
          devicePixelRatio: view.devicePixelRatio,
        ),
      );

      final pipelineOwner = PipelineOwner();
      pipelineOwner.rootNode = renderView;
      renderView.prepareInitialFrame();

      final buildOwner = BuildOwner(focusManager: FocusManager());
      final rootElement = RenderObjectToWidgetAdapter<RenderBox>(
        container: repaintBoundary,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            color: Colors.white,
            constraints: BoxConstraints(maxWidth: maxWidth),
            padding: const EdgeInsets.all(4),
            child: Math.tex(
              prepared,
              mathStyle: MathStyle.text,
              textStyle: const TextStyle(
                fontSize: 14,
                color: Colors.black,
                height: 1.2,
              ),
            ),
          ),
        ),
      ).attachToRenderTree(buildOwner);

      buildOwner.buildScope(rootElement);
      buildOwner.finalizeTree();
      pipelineOwner
        ..flushLayout()
        ..flushCompositingBits()
        ..flushPaint();

      final image = await repaintBoundary.toImage(pixelRatio: 2.0);
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final png = byteData.buffer.asUint8List();
      _cache[key] = png;
      return png;
    } catch (_) {
      return null;
    }
  }

  static void clearCache() => _cache.clear();
}
