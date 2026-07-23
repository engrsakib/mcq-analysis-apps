import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mcqanalysis/core/universal_widgets/s_snackbar.dart';

class FacebookPageWidget extends StatelessWidget {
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
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header
          Row(
            children: [
              Icon(Icons.facebook, color: Color(0xFF1877F2)),
              SizedBox(width: 8),
              Text(
                "Facebook Pages",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          /// 2 Column Grid
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: pages.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 5,
              mainAxisSpacing: 5,
              mainAxisExtent: 85,
            ),
            itemBuilder: (context, index) {
              final page = pages[index];

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _openLink(page['link']!),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(0xFF1877F2).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      /// Icon
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.flag, size: 14, color: Color(0xFF1877F2)),
                      ),

                      SizedBox(width: 8),

                      /// Text
                      Expanded(
                        child: Text(
                          page['name']!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      SizedBox(width: 4),

                      Icon(Icons.open_in_new, size: 14, color: Colors.blue),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}