import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../const/string_const/icon_path.dart';

/// Preloads the custom nav SVG assets from [assets/icons] for release builds.
abstract final class SvgAssets {
  static const List<String> navIcons = [
    IconPath.examIcon,
    IconPath.bookIcon,
  ];

  static Future<void> preload() async {
    for (final asset in navIcons) {
      try {
        await rootBundle.loadString(asset);

        final loader = SvgAssetLoader(asset);
        await svg.cache.putIfAbsent(
          loader.cacheKey(null),
          () => loader.loadBytes(null),
        );
      } on Object {
        // Keep startup resilient; [AppSvgIcon] loads the same asset at runtime.
      }
    }
  }
}
