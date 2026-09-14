import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';

class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
  });

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 12.w, 12.h),
      child: Row(
        children: [
          Text(
            title,
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: SColor.textPrimary,
            ),
          ),
          if (onSeeAll != null) ...[
            const Spacer(),
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                foregroundColor: SColor.primary,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'See all',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class HomeSurfaceCard extends StatelessWidget {
  const HomeSurfaceCard({
    super.key,
    required this.child,
    this.width,
    this.margin,
    this.padding,
    this.borderRadius,
    this.borderColor,
  });

  final Widget child;
  final double? width;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      margin: margin ?? EdgeInsets.only(right: 12.w),
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(16.r),
        border: Border.all(
          color: borderColor ?? SColor.borderColor.withValues(alpha: 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: SColor.primary.withValues(alpha: 0.04),
            blurRadius: 14.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: child,
    );
  }
}

class HomeEmptyHint extends StatelessWidget {
  const HomeEmptyHint({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: SColor.borderColor.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 20.r,
              color: SColor.textSecondary,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: SColor.textSecondary,
                  fontSize: 13.sp,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

BoxDecoration homeMinimalDecoration({BorderRadius? borderRadius}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: borderRadius ?? BorderRadius.circular(16),
    border: Border.all(color: SColor.borderColor.withValues(alpha: 0.65)),
    boxShadow: [
      BoxShadow(
        color: SColor.primary.withValues(alpha: 0.04),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
