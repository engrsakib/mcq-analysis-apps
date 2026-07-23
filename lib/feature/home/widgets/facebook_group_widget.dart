import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mcqanalysis/core/universal_widgets/s_snackbar.dart';

class FacebookGroupWidget extends StatelessWidget {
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
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Title
          Row(
            children: [
              Icon(Icons.groups_rounded, color: Color(0xFF1877F2)),
              SizedBox(width: 8),
              Text(
                "Facebook Groups",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          /// Groups Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: groups.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 5,
              mainAxisSpacing: 5,
              mainAxisExtent: 85,
            ),
            itemBuilder: (context, index) {
              final group = groups[index];

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _openLink(group['link']!),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1877F2).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.group,
                        size: 16,
                        color: Color(0xFF1877F2),
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          group['name']!,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          )
        ],
      ),
    );
  }
}