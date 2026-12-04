import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/html_content.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../controllers/notification_list_controller.dart';
import '../models/notification_model.dart';

class NotificationScreen extends StatefulWidget {
  NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationListController controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<NotificationListController>()) {
      Get.delete<NotificationListController>(force: true);
    }
    controller = Get.put(NotificationListController());
    controller.fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: SAppBar(title: 'Notifications'),
      body: Obx(() {
        if (controller.isLoading.value) return _buildShimmerList();
        if (controller.hasError.value) return _buildError(controller);
        if (controller.notifications.isEmpty) return _buildEmpty();
        return _buildList(controller);
      }),
    );
  }

  // ─── Notification List ─────────────────────────────────────────────────────

  Widget _buildList(NotificationListController controller) {
    // Group notifications by date
    final groups = _groupByDate(controller.notifications);

    return RefreshIndicator(
      color: SColor.primary,
      onRefresh: () => controller.fetchNotifications(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final entry = groups[index];
          if (entry is String) {
            // Date header
            return _buildDateHeader(entry);
          }
          final item = entry as NotificationModel;
          return _buildNotificationTile(item);
        },
      ),
    );
  }

  /// Returns a flat list alternating between String (date headers) and NotificationModel
  List<dynamic> _groupByDate(List<NotificationModel> items) {
    final result = <dynamic>[];
    String? lastLabel;
    for (final item in items) {
      final label = _dateLabel(item.time);
      if (label != lastLabel) {
        result.add(label);
        lastLabel = label;
      }
      result.add(item);
    }
    return result;
  }

  String _dateLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final day = DateTime(dt.year, dt.month, dt.day);
    if (day == today) return 'Today';
    if (day == yesterday) return 'Yesterday';
    return DateFormat('dd MMMM yyyy').format(dt);
  }

  Widget _buildDateHeader(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Divider(color: Colors.grey.shade200, height: 1)),
        ],
      ),
    );
  }

  Widget _buildNotificationTile(NotificationModel item) {
    final moduleIcon = _moduleIcon(item.module);
    final moduleColor = _moduleColor(item.module);
    final timeStr = DateFormat('hh:mm a').format(item.time.toLocal());

    return InkWell(
      onTap: () {
        if (!item.isRead) {
          controller.markAsRead(item.id);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: item.isRead ? Colors.white : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isRead ? Colors.grey.shade100 : SColor.primary.withValues(alpha: 0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: moduleColor.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: moduleColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(moduleIcon, color: moduleColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: NotificationRichBody(
                          htmlOrText: item.title,
                          textStyle: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                item.isRead ? FontWeight.w600 : FontWeight.w800,
                            color: Colors.black87,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeStr,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  NotificationRichBody(
                    htmlOrText: item.description,
                    textStyle: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: moduleColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _moduleLabel(item.module),
                      style: TextStyle(
                        fontSize: 11,
                        color: moduleColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  // ─── Module Helpers ────────────────────────────────────────────────────────

  IconData _moduleIcon(String module) {
    switch (module) {
      case 'admin-broadcast':
        return Icons.campaign_outlined;
      case 'study-plan':
        return Icons.menu_book_rounded;
      case 'books':
        return Icons.auto_stories_rounded;
      case 'exam':
        return Icons.quiz_rounded;
      case 'video':
      case 'youtube':
        return Icons.ondemand_video_rounded;
      case 'announcement':
        return Icons.campaign_rounded;
      case 'result':
        return Icons.emoji_events_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _moduleColor(String module) {
    switch (module) {
      case 'admin-broadcast':
        return SColor.primary;
      case 'study-plan':
        return const Color(0xFF3B82F6); // blue
      case 'books':
        return const Color(0xFF10B981); // emerald
      case 'exam':
        return const Color(0xFFF59E0B); // amber
      case 'video':
      case 'youtube':
        return const Color(0xFFEF4444); // red
      case 'announcement':
        return const Color(0xFF8B5CF6);
      case 'result':
        return const Color(0xFFF97316);
      default:
        return SColor.primary ?? const Color(0xFF6366F1);
    }
  }

  String _moduleLabel(String module) {
    switch (module) {
      case 'admin-broadcast':
        return 'Admin message';
      case 'study-plan':
        return 'Study Plan';
      case 'books':
        return 'Books';
      case 'exam':
        return 'Exam';
      case 'video':
      case 'youtube':
        return 'Video';
      case 'announcement':
        return 'Announcement';
      case 'result':
        return 'Result';
      default:
        return module.replaceAll('-', ' ');
    }
  }

  // ─── States ────────────────────────────────────────────────────────────────

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.notifications_off_outlined,
                size: 44, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 20),
          Text(
            'No Notifications Yet',
            style: STextTheme.subHeadLine()
                .copyWith(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            "You're all caught up!\nWe'll notify you when something new arrives.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildError(NotificationListController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.wifi_off_rounded,
                  size: 44, color: Colors.red.shade300),
            ),
            const SizedBox(height: 20),
            Text(
              'Something went wrong',
              style: STextTheme.subHeadLine()
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14, color: Colors.grey.shade500, height: 1.5),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: controller.fetchNotifications,
              style: ElevatedButton.styleFrom(
                backgroundColor: SColor.primary,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: 6,
      itemBuilder: (_, index) => _ShimmerTile(delay: index * 80),
    );
  }
}

// ─── Shimmer Tile ──────────────────────────────────────────────────────────

class _ShimmerTile extends StatefulWidget {
  final int delay;
  const _ShimmerTile({required this.delay});

  @override
  State<_ShimmerTile> createState() => _ShimmerTileState();
}

class _ShimmerTileState extends State<_ShimmerTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Opacity(
        opacity: _anim.value,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _box(44, 44, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _box(16, double.infinity),
                    const SizedBox(height: 8),
                    _box(13, 160),
                    const SizedBox(height: 10),
                    _box(22, 80, radius: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _box(double height, double width, {double radius = 8}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}