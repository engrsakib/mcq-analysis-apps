import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/announcement_controller.dart';

class AnnouncementArchiveScreen extends StatefulWidget {
  const AnnouncementArchiveScreen({super.key});

  @override
  State<AnnouncementArchiveScreen> createState() =>
      _AnnouncementArchiveScreenState();
}

class _AnnouncementArchiveScreenState extends State<AnnouncementArchiveScreen> {
  final AnnouncementController _controller = Get.put(AnnouncementController());

  @override
  void initState() {
    super.initState();
    _controller.fetchAnnouncements();
  }

  Future<void> _openLink(String link) async {
    final uri = Uri.tryParse(link);
    if (uri == null) return;

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: SColor.primary,
        foregroundColor: Colors.white,
        title: const Text('Announcements'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (_controller.isLoading.value && _controller.announcements.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_controller.announcements.isEmpty) {
          return RefreshIndicator(
            onRefresh: _controller.fetchAnnouncements,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Center(
                  child: Text(
                    'No announcements yet',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _controller.fetchAnnouncements,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: _controller.announcements.length,
            itemBuilder: (context, index) {
              final announcement = _controller.announcements[index];
              final hasLink = announcement.link != null &&
                  announcement.link!.trim().isNotEmpty;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ExpansionTile(
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          announcement.title,
                          style: STextTheme.subHeadLine().copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!announcement.isRead)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'NEW',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitle: announcement.createdAt != null
                      ? Text(
                          DateTimeUtils.formatDate(announcement.createdAt!),
                          style: STextTheme.subHeadLine().copyWith(
                            fontSize: 12,
                            color: SColor.textSecondary,
                          ),
                        )
                      : null,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Html(
                            data: announcement.body,
                            style: {
                              'body': Style(
                                margin: Margins.zero,
                                padding: HtmlPaddings.zero,
                                fontSize: FontSize(14),
                                lineHeight: const LineHeight(1.5),
                                color: SColor.textPrimary,
                              ),
                            },
                          ),
                          if (hasLink) ...[
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: () => _openLink(announcement.link!),
                              icon: const Icon(Icons.open_in_new_rounded),
                              label: const Text('Open link'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
