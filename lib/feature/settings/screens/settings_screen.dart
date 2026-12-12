import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/const/string_const/icon_path.dart';
import '../../../core/local_storage/user_status.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/app_svg_icon.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../../core/utils/app_version_loader.dart';
import '../../../routing/route_name.dart';
import '../../announcements/screens/announcement_archive_screen.dart';
import '../../exam/screens/subjective_exam_screen.dart';
import '../../initial/controllers/initial_controller.dart';
import '../controllers/user_info_controller.dart';
import '../widgets/more_grid_tile.dart';
import '../widgets/more_menu_item.dart';
import '../widgets/profile_sheet.dart';
import 'personal_growth_screen.dart';
import '../../study_room/screens/study_room_list_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final UserInfoController userInfoController;

  @override
  void initState() {
    super.initState();
    userInfoController = Get.put(UserInfoController());
  }

  void _logout() {
    UserStatus.clearUserData();
    UserStatus.setIsLoggedIn(false);
    Get.offAllNamed(RouteNames.login);
  }

  void _openProfile() {
    Get.bottomSheet(
      ProfileSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surfaceAlt,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Text(
                  'Menu',
                  style: STextTheme.headLine().copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: SColor.textPrimary,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Obx(() {
                  final isLoading = userInfoController.isLoading.value;
                  final users = userInfoController.userInfoList;
                  final user = users.isEmpty ? null : users.first;

                  return _ProfileHeader(
                    isLoading: isLoading,
                    name: user?.name ?? 'Guest User',
                    imageUrl: user?.image ?? '',
                    onTap: _openProfile,
                  );
                }),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MoreSectionLabel('Explore'),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.92,
                      children: [
                        MoreGridTile(
                          icon: const Icon(
                            Icons.leaderboard_outlined,
                            color: SColor.primary,
                            size: 24,
                          ),
                          title: 'Leaderboard',
                          iconBackground: SColor.cardAccent,
                          onTap: () =>
                              Get.find<InitialController>().openLeaderboard(),
                        ),
                        MoreGridTile(
                          icon: const Icon(
                            Icons.mic_none_rounded,
                            color: SColor.primary,
                            size: 24,
                          ),
                          title: 'Study Room',
                          iconBackground: SColor.cardAccent,
                          onTap: () => Get.to(
                            () => const StudyRoomListScreen(),
                          ),
                        ),
                        MoreGridTile(
                          icon: const Icon(
                            Icons.show_chart_rounded,
                            color: Color(0xFF2E7D32),
                            size: 24,
                          ),
                          title: 'Personal Growth',
                          iconBackground: const Color(0xFFE8F5E9),
                          onTap: () => Get.to(() => const PersonalGrowthScreen()),
                        ),
                        MoreGridTile(
                          icon: AppSvgIcon(
                            asset: IconPath.examIcon,
                            color: SColor.primary,
                          ),
                          title: 'Exams',
                          onTap: () => Get.find<InitialController>()
                              .onTap(InitialController.examTabIndex),
                        ),
                        MoreGridTile(
                          icon: const Icon(
                            Icons.fact_check_rounded,
                            color: Color(0xFF6A1B9A),
                            size: 24,
                          ),
                          title: 'Subjective Test',
                          iconBackground: const Color(0xFFF3E5F5),
                          onTap: () =>
                              Get.to(() => const SubjectiveExamScreen()),
                        ),
                        MoreGridTile(
                          icon: AppSvgIcon(
                            asset: IconPath.bookIcon,
                            color: SColor.primary,
                          ),
                          title: 'Books',
                          onTap: () =>
                              Get.find<InitialController>().openBooksExternalLink(),
                        ),
                        MoreGridTile(
                          icon: const Icon(
                            Icons.campaign_outlined,
                            color: Color(0xFFE65100),
                            size: 24,
                          ),
                          title: 'Announcements',
                          iconBackground: const Color(0xFFFFF3E0),
                          onTap: () =>
                              Get.to(() => const AnnouncementArchiveScreen()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MoreSectionLabel('Connect'),
                    MoreSectionCard(
                      children: [
                        MoreMenuItem(
                          icon: _smallNetworkIcon(
                            'https://upload.wikimedia.org/wikipedia/commons/0/05/Facebook_Logo_%282019%29.png',
                            fallback: const Icon(
                              Icons.facebook_rounded,
                              size: 22,
                              color: Color(0xFF1877F2),
                            ),
                          ),
                          title: 'Gazi Mizanur Rahman',
                          subtitle: 'Join our Facebook group',
                          showDivider: true,
                          onTap: () => _openUrl(
                            'https://www.facebook.com/groups/gazimizan',
                            'Could not open the Facebook page.',
                          ),
                        ),
                        MoreMenuItem(
                          icon: _smallNetworkIcon(
                            'https://upload.wikimedia.org/wikipedia/commons/e/ef/Youtube_logo.png',
                            fallback: const Icon(
                              Icons.play_circle_fill_rounded,
                              size: 22,
                              color: Color(0xFFFF0000),
                            ),
                          ),
                          title: 'BCS Preliminary Analysis',
                          subtitle: 'Watch on YouTube',
                          showDivider: false,
                          onTap: () => _openUrl(
                            'https://www.youtube.com/@BCSPreliminaryAnalysis',
                            'Could not open the YouTube channel.',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MoreSectionLabel('Settings'),
                    MoreSectionCard(
                      children: [
                        MoreMenuItem(
                          icon: const Icon(
                            Icons.history_rounded,
                            size: 22,
                            color: SColor.primary,
                          ),
                          title: 'Activity Log',
                          subtitle: 'Exam start, submit, offline & proctoring',
                          onTap: () => Get.toNamed(RouteNames.activityLog),
                        ),
                        MoreMenuItem(
                          icon: const Icon(
                            Icons.share_outlined,
                            size: 22,
                            color: SColor.primary,
                          ),
                          title: 'Share this app',
                          onTap: _shareApp,
                        ),
                        MoreMenuItem(
                          icon: const Icon(
                            Icons.star_outline_rounded,
                            size: 22,
                            color: SColor.primary,
                          ),
                          title: 'Rate this app',
                          onTap: _rateApp,
                        ),
                        MoreMenuItem(
                          icon: Image.asset(
                            IconPath.shildIcon,
                            width: 22,
                            height: 22,
                            color: SColor.primary,
                          ),
                          title: 'Terms & Privacy',
                          showDivider: false,
                          onTap: () => Get.toNamed(RouteNames.tramsAndPrivacy),
                        ),
                        MoreMenuItem(
                          icon: const Icon(
                            Icons.support_agent_rounded,
                            size: 22,
                            color: SColor.primary,
                          ),
                          title: 'Contact us',
                          subtitle: 'Get help from our support team',
                          showDivider: false,
                          onTap: () => Get.toNamed(RouteNames.contactWithAdmin),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                child: OutlinedButton.icon(
                  onPressed: _logout,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: SColor.error,
                    side: BorderSide(
                      color: SColor.error.withValues(alpha: 0.35),
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: Text(
                    'Log out',
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: SColor.error,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openUrl(String url, String errorMessage) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      SSnackbar.showError(errorMessage);
    }
  }

  Future<void> _shareApp() async {
    final packageInfo = await AppVersionLoader.loadPackageInfo();
    final appLink =
        'https://play.google.com/store/apps/details?id=${packageInfo.packageName}';
    Share.share('Check out this amazing MCQ Analysis app: $appLink');
  }

  static Widget _smallNetworkIcon(String url, {required Widget fallback}) {
    return SizedBox(
      width: 22,
      height: 22,
      child: Image.network(
        url,
        width: 22,
        height: 22,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => fallback,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const SizedBox(
            width: 22,
            height: 22,
            child: Center(
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 1.5),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _rateApp() async {
    final packageInfo = await AppVersionLoader.loadPackageInfo();
    final uri = Uri.parse(
      'https://play.google.com/store/apps/details?id=${packageInfo.packageName}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      SSnackbar.showError('Could not open the Play Store page.');
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.isLoading,
    required this.name,
    required this.imageUrl,
    required this.onTap,
  });

  final bool isLoading;
  final String name;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SColor.borderColor.withValues(alpha: 0.6)),
            boxShadow: [
              BoxShadow(
                color: SColor.primary.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildAvatar(),
                const SizedBox(width: 14),
                Expanded(child: _buildInfo()),
                Icon(
                  Icons.chevron_right_rounded,
                  color: SColor.textSecondary.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    if (isLoading) {
      return Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: SColor.cardAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    if (_isLoadableProfileImageUrl(imageUrl)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          imageUrl,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, __, ___) => _avatarFallback(initial),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: SColor.cardAccent,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
        ),
      );
    }

    return _avatarFallback(initial);
  }

  static bool _isLoadableProfileImageUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    return (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Widget _avatarFallback(String initial) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: SColor.cardAccent,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: STextTheme.headLine().copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: SColor.primary,
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isLoading)
          Text(
            'Loading profile...',
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SColor.textPrimary,
            ),
          )
        else ...[
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: SColor.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'View profile & account',
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 13,
              color: SColor.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 4),
        const _ProfileAppVersionLabel(),
      ],
    );
  }
}

class _ProfileAppVersionLabel extends StatefulWidget {
  const _ProfileAppVersionLabel();

  @override
  State<_ProfileAppVersionLabel> createState() =>
      _ProfileAppVersionLabelState();
}

class _ProfileAppVersionLabelState extends State<_ProfileAppVersionLabel> {
  late final Future<String> _versionFuture = AppVersionLoader.displayLabel();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _versionFuture,
      builder: (context, snapshot) {
        final label = snapshot.hasData && snapshot.data!.isNotEmpty
            ? snapshot.data!
            : snapshot.connectionState == ConnectionState.waiting
                ? 'Version: …'
                : null;
        if (label == null) {
          return const SizedBox.shrink();
        }
        return Text(
          label,
          style: STextTheme.subHeadLine().copyWith(
            fontSize: 12,
            color: SColor.textSecondary.withValues(alpha: 0.85),
          ),
        );
      },
    );
  }
}
