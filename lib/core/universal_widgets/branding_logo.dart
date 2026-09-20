import 'package:flutter/material.dart';

import '../const/string_const/image_path.dart';

enum BrandingLogoSize { appBar, authHero }

/// Responsive MCQ Analysis logo — scales on phones, tablets, and web.
class BrandingLogo extends StatelessWidget {
  const BrandingLogo({
    super.key,
    this.size = BrandingLogoSize.authHero,
  });

  final BrandingLogoSize size;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    final double width = switch (size) {
      BrandingLogoSize.appBar => (screenWidth * 0.48).clamp(180.0, 280.0),
      BrandingLogoSize.authHero => (screenWidth * 0.82).clamp(280.0, 520.0),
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
