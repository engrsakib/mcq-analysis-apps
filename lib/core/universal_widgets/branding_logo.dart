import 'package:flutter/material.dart';

import '../const/string_const/image_path.dart';

enum BrandingLogoSize { appBar, authHero }

/// Responsive MCQ Analysis logo — scales on phones, tablets, and web.
class BrandingLogo extends StatelessWidget {
  const BrandingLogo({
    super.key,
    this.size = BrandingLogoSize.authHero,
  });

  /// Global logo scale (10% larger than baseline responsive sizes).
  static const double scale = 1.1;

  final BrandingLogoSize size;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    final double width = switch (size) {
      BrandingLogoSize.appBar =>
        (screenWidth * 0.48 * scale).clamp(198.0, 308.0),
      BrandingLogoSize.authHero =>
        (screenWidth * 0.82 * scale).clamp(308.0, 572.0),
    };

    final double height = switch (size) {
      BrandingLogoSize.appBar => width * 0.38,
      BrandingLogoSize.authHero => width * 0.42,
    };

    return Image.asset(
      ImagePath.logo,
      width: width,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      cacheHeight: 800,
      gaplessPlayback: true,
    );
  }
}
