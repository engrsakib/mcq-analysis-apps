import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders SVG assets from [assets/icons] with a tint color.
/// Does not substitute Material or other fallback icons.
class AppSvgIcon extends StatelessWidget {
  const AppSvgIcon({
    super.key,
    required this.asset,
    required this.color,
    this.size = 24,
  });

  final String asset;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        child: SvgPicture.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.contain,
          clipBehavior: Clip.none,
          allowDrawingOutsideViewBox: true,
          alignment: Alignment.center,
          matchTextDirection: false,
          semanticsLabel: asset,
        ),
      ),
    );
  }
}
