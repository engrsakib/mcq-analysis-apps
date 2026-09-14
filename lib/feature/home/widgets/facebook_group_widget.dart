import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:mcqanalysis/core/universal_widgets/s_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import 'home_section_widgets.dart';

class FacebookGroupWidget extends StatelessWidget {
  FacebookGroupWidget({super.key});

  final List<Map<String, String>> groups = [
    {
      'name': 'Gazi Mizanur Rahman',
      'link': 'https://www.facebook.com/groups/gazimizan/?ref=share_group_link#'
    },
    {
      'name': 'শিক্ষক নিবন্ধন Analysis',
      'link': 'https://www.facebook.com/groups/NTRCAAnalysis/?ref=share_group_link#'
    },
    {
      'name': 'প্রাইমারি শিক্ষক নিয়োগ Analysis',
      'link': 'https://www.facebook.com/groups/PrimaryAnalysis/?ref=share_group_link#'
    },
    {
      'name': 'BCS Preliminary Analysis',
      'link': 'https://www.facebook.com/groups/BCSPreliAnalysis/?ref=share_group_link#'
    },
    {
      'name': 'NTRCA প্রতিষ্ঠান প্রধান ও সহকারী প্রধান নিয়োগ Analysis',
      'link': 'https://www.facebook.com/share/g/1Kdx77tkJd/'
    },
    {
      'name': 'গাজী মিজানুর রহমান স্যার',
      'link': 'https://www.facebook.com/groups/3081021082214177'
    }
  ];

  void _openLink(String url) async {
    if (Uri.tryParse(url)?.hasAbsolutePath ?? false) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      SSnackbar.showError('Invalid URL: $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: homeMinimalDecoration(borderRadius: BorderRadius.circular(16.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Facebook Groups',
              style: STextTheme.subHeadLine().copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: SColor.textPrimary,
              ),
            ),
            SizedBox(height: 14.h),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: groups.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
                mainAxisExtent: 72.h,
              ),
              itemBuilder: (context, index) {
                final group = groups[index];
                return Material(
                  color: const Color(0xFFEEF3FB),
                  borderRadius: BorderRadius.circular(12.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12.r),
                    onTap: () => _openLink(group['link']!),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 8.h,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.groups_outlined,
                            size: 18.r,
                            color: const Color(0xFF1877F2),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              group['name']!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: SColor.textPrimary,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
