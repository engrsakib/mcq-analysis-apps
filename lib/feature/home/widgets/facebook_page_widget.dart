import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:mcqanalysis/core/universal_widgets/s_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import 'home_section_widgets.dart';

class FacebookPageWidget extends StatelessWidget {
  FacebookPageWidget({super.key});

  final List<Map<String, String>> pages = [
    {
      'name': 'Gazi Mizanur Rahman',
      'link': 'https://www.facebook.com/share/1aB7rP6z5Y/'
    },
    {
      'name': 'প্রাইমারি শিক্ষক নিয়োগ Analysis',
      'link': 'https://www.facebook.com/share/1G3Nh13Cgp/'
    },
    {
      'name': 'শিক্ষক নিবন্ধন Analysis',
      'link': 'https://www.facebook.com/share/18kuTt5DdZ/'
    },
    {
      'name': 'BCS Preliminary Analysis',
      'link': 'https://www.facebook.com/share/1YqC6eHepg/'
    },
    {
      'name': 'NTRCA প্রতিষ্ঠান প্রধান ও সহকারী প্রধান নিয়োগ Analysis',
      'link': 'https://www.facebook.com/share/1X9ZgWA2WE/'
    },
    {
      'name': 'প্রশাসনিক ব্যবস্থাপনা, আর্থিক ব্যবস্থাপনা ও অধিদপ্তর সংশ্লিষ্ট বিষয়াদি',
      'link': 'https://www.facebook.com/share/1CywGgstpN/'
    },
    {
      'name': 'NTRCA প্রতিষ্ঠান প্রধান ও সহকারী প্রধান নিয়োগ Viva Analysis',
      'link': 'https://www.facebook.com/share/1AXAG78bd4/'
    },
    {
      'name': 'Authentic Model Test & Short Suggestion',
      'link': 'https://www.facebook.com/share/1CGxyfmYFv/'
    },
    {
      'name': 'প্রাইমারি শিক্ষক নিয়োগ Viva Analysis',
      'link': 'https://www.facebook.com/share/1GtB3Lxt1m/'
    },
    {
      'name': 'BCS Real Model Test',
      'link': 'https://www.facebook.com/share/1GByHqd4yu/'
    },
    {
      'name': 'Final Model Test & Short Suggestion',
      'link': 'https://www.facebook.com/share/1CtQRA3B5T/'
    },
    {
      'name': 'MCQ Analysis',
      'link': 'https://www.facebook.com/share/1KYSxRPWro/'
    },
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
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: homeMinimalDecoration(borderRadius: BorderRadius.circular(16.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Facebook Pages',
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
              itemCount: pages.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
                mainAxisExtent: 72.h,
              ),
              itemBuilder: (context, index) {
                final page = pages[index];
                return Material(
                  color: const Color(0xFFEEF3FB),
                  borderRadius: BorderRadius.circular(12.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12.r),
                    onTap: () => _openLink(page['link']!),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 8.h,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.flag_outlined,
                            size: 18.r,
                            color: const Color(0xFF1877F2),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              page['name']!,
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
