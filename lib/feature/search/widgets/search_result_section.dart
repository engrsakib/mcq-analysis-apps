import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';

class SearchResultSection extends StatelessWidget {
  final String title;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;
  final List<Widget> children;

  const SearchResultSection({
    super.key,
    required this.title,
    required this.total,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 8.h),
          child: Text(
            '$title ($total)',
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: SColor.textPrimary,
            ),
          ),
        ),
        ...children,
        if (hasMore)
          Center(
            child: isLoadingMore
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : TextButton(
                    onPressed: onLoadMore,
                    child: Text(
                      'Load more',
                      style: TextStyle(
                        color: SColor.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.sp,
                      ),
                    ),
                  ),
          ),
      ],
    );
  }
}
