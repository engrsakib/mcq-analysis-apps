import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../core/theme/SColor.dart';

class SAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isLeading;

  SAppBar({
    super.key,
    required this.title,
    this.isLeading = true,
  });

  @override
  Size get preferredSize => Size.fromHeight(56.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: SColor.primary,
      elevation: 0,
      toolbarHeight: 56.h,
      centerTitle: true,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      leading: isLeading
          ? Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.white, size: 24.r),
                padding: EdgeInsets.all(8.r),
                constraints: BoxConstraints(minWidth: 40.w, minHeight: 40.h),
                onPressed: () => Navigator.of(context).pop(),
              ),
            )
          : null,
      title: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        child: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
