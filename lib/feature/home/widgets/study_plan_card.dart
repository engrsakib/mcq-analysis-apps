import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../models/study_plan_model.dart';
import 'home_section_widgets.dart';

class StudyPlanCard extends StatelessWidget {
  final StudyPlanModel plan;
  final VoidCallback? onTap;

  const StudyPlanCard({super.key, required this.plan, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: homeMinimalDecoration(),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (plan.thumbnailUrl.isNotEmpty)
              Image.network(
                plan.thumbnailUrl,
                height: 140.h,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _chip(plan.category, SColor.cardAccent, SColor.primary),
                      SizedBox(width: 8.w),
                      _chip(
                        plan.status,
                        plan.status == 'active'
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFFEBEE),
                        plan.status == 'active'
                            ? const Color(0xFF2E7D32)
                            : SColor.error,
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    plan.title,
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: SColor.textPrimary,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    plan.description.replaceAll(RegExp(r'<[^>]*>'), ''),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: SColor.textSecondary,
                      fontSize: 13.sp,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color bg, Color fg) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
