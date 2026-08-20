import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/const/size_const/dynamic_size.dart';
import '../../../core/const/string_const/icon_path.dart';
import '../../../core/local_storage/user_status.dart';
import '../../../core/theme/SColor.dart';
import '../../../routing/route_name.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../exam/screens/subjective_exam_screen.dart';
import '../../home/screens/study_plan_screen.dart';
import '../../initial/controllers/initial_controller.dart';
import '../../announcements/screens/announcement_archive_screen.dart';
import '../controllers/user_info_controller.dart';
import '../widgets/profile_sheet.dart';
import 'personal_growth_screen.dart';
import '../widgets/more_grid_tile.dart';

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

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: _logout,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: SColor.error,
          side: const BorderSide(color: SColor.error, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.logout_rounded, size: 22),
        label: Text(
          'Logout',
          style: STextTheme.subHeadLine().copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: SColor.error,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: SColor.primary,
        title: Text('More',style: TextStyle(
          color:Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        )),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.all(DynamicSize.large()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Tile
            Obx(
                () {

                  if(userInfoController.isLoading.value){
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: SColor.textPrimary,
                        child: CircularProgressIndicator(color: SColor.primary, strokeWidth: 2,),
                      ),
                      title: Text(
                        'Loading...',
                        style: STextTheme.subHeadLine().copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: SColor.textPrimary,
                        ),
                      ),
                    );
                  }

                  if (userInfoController.userInfoList.isEmpty) {
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: SColor.textPrimary,
                        child: Text(
                          '?',
                          style: STextTheme.headLine().copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: SColor.primary,
                          ),
                        ),
                      ),
                      title: Text(
                        userInfoController.isLoading.value ? 'Loading...' : 'Guest User',
                        style: STextTheme.subHeadLine().copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: SColor.textPrimary,
                        ),
                      ),

                    );
                  }

                  return ListTile(
                    leading: userInfoController.userInfoList.first.image.isNotEmpty
                        ? CircleAvatar(
                      backgroundImage: NetworkImage(userInfoController.userInfoList.first.image),
                    )
                        : CircleAvatar(
                      backgroundColor: SColor.textPrimary,
                      child: Text(
                        userInfoController.userInfoList.first.name.isNotEmpty
                            ? userInfoController.userInfoList.first.name[0]
                            : '?',
                        style: STextTheme.headLine().copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: SColor.primary,
                        ),
                      ),
                    ),
                    title: Text(
                      userInfoController.userInfoList.first.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis, // নাম অনেক বড় হলে কেটে না গিয়ে ... দেখাবে
                      style: STextTheme.subHeadLine().copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: SColor.textPrimary,
                      ),
                    ),
                    trailing: IconButton(
                      padding: EdgeInsets.zero, // অতিরিক্ত প্যাডিং তুলে দেওয়া হয়েছে
                      constraints: const BoxConstraints(), // আইকনের ডিফল্ট সাইজ কমানো হয়েছে
                      onPressed: _logout,
                      icon: Image.asset(
                        IconPath.exitIcon,
                        width: 24,
                        height: 24,
                        color: SColor.textPrimary,
                      ),
                    ),
                    onTap: () {
                      Get.bottomSheet(
                        ProfileSheet(),
                        isScrollControlled: true,
                      );
                    },
                  );;
                },
            ),
            SizedBox(height: DynamicSize.small()),

            // Grid of primary action tiles (two-column responsive grid)
            Builder(builder: (context) {
              final tiles = <Widget>[
                MoreGridTile(
                  color: SColor.primary,
                  icon: Image.asset(IconPath.leaderboardIcon, width: 26, color: SColor.background),
                  title: 'Leaderboard',
                  subtitle: 'Check your ranking among peers',
                  onTap: () => Get.find<InitialController>().openLeaderboard(),
                ),
                MoreGridTile(
                  color: const Color(0xFF2E7D32),
                  icon: const Icon(Icons.show_chart_rounded, color: Colors.white, size: 22),
                  title: 'Personal Growth',
                  subtitle: 'Track your performance over time',
                  onTap: () => Get.to(() => const PersonalGrowthScreen()),
                ),
                MoreGridTile(
                  color: const Color(0xFFE65100),
                  icon: const Icon(Icons.campaign_rounded, color: Colors.white, size: 22),
                  title: 'Announcements',
                  subtitle: 'View all announcements',
                  onTap: () => Get.to(() => const AnnouncementArchiveScreen()),
                ),
                MoreGridTile(
                  color: SColor.secondary,
                  icon: SvgPicture.asset(
                    IconPath.examIcon,
                    width: 22,
                    height: 22,
                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                  title: 'Exam',
                  subtitle: 'Take a model test exam',
                  onTap: () => Get.find<InitialController>().onTap(InitialController.examTabIndex),
                ),
                MoreGridTile(
                  color: const Color(0xFF6A1B9A),
                  icon: const Icon(Icons.fact_check_rounded, color: Colors.white, size: 22),
                  title: 'Subjective Model Test',
                  subtitle: 'Bangla, English, Math, GK, Science & ICT model tests',
                  onTap: () => Get.to(() => const SubjectiveExamScreen()),
                ),
              ];

              return GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 3.6,
                children: tiles,
              );
            }),

            ListTile(
              onTap: () async {
                final Uri url = Uri.parse("https://www.facebook.com/groups/gazimizan");
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  SSnackbar.showError("Could not open the Facebook page.");
                }
              },
              leading: Image.network(
                'https://upload.wikimedia.org/wikipedia/en/thumb/0/04/Facebook_f_logo_%282021%29.svg/3840px-Facebook_f_logo_%282021%29.svg.png',
                width: 24,
              ),
              title: Text('Gazi Mizanur Rahman',style: STextTheme.subHeadLine().copyWith(fontSize: 16,fontWeight: FontWeight.w600,color: SColor.textPrimary)),
            ),
            ListTile(
              onTap: () async {
                final Uri url = Uri.parse("https://www.youtube.com/@BCSPreliminaryAnalysis");
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  SSnackbar.showError("Could not open the YouTube channel.");
                }
              },
              leading: Image.network(
                'https://upload.wikimedia.org/wikipedia/commons/e/ef/Youtube_logo.png',
                width: 24,
              ),
              title: Text('Youtube - BCS Preliminary Analysis',style: STextTheme.subHeadLine().copyWith(fontSize: 16,fontWeight: FontWeight.w600,color: SColor.textPrimary)),
            ),
            // Share this app Tile
            ListTile(
              onTap: () async {
                PackageInfo packageInfo = await PackageInfo.fromPlatform();
                String packageName = packageInfo.packageName; // এটা অটো আপনার App ID নিয়ে নিবে

                String appLink = "https://play.google.com/store/apps/details?id=$packageName";
                Share.share('Check out this amazing MCQ Analysis app: $appLink');
              },
              leading: Icon(Icons.share, size: 24, color: SColor.textPrimary),
              title: Text('Share this app',style: STextTheme.subHeadLine().copyWith(fontSize: 16,fontWeight: FontWeight.w600,color: SColor.textPrimary)),
            ),


            ListTile(
              onTap: () async {
                PackageInfo packageInfo = await PackageInfo.fromPlatform();
                String packageName = packageInfo.packageName;

                final Uri url = Uri.parse("https://play.google.com/store/apps/details?id=$packageName");

                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  SSnackbar.showError("Could not open the Play Store page.");
                }
              },
              leading: Icon(Icons.star_rate_outlined, size: 24, color: SColor.textPrimary),
              title: Text('Rate this app',style: STextTheme.subHeadLine().copyWith(fontSize: 16,fontWeight: FontWeight.w600,color: SColor.textPrimary)),
            ),

            // Terms and Privacy Tile
            ListTile(
              onTap: (){
                Get.toNamed(RouteNames.tramsAndPrivacy);
              },
              leading: Image.asset(IconPath.shildIcon,width: 24,height: 24,color: SColor.textPrimary,),
              title: Text('Terms and Privacy Policy',style: STextTheme.subHeadLine().copyWith(fontSize: 16,fontWeight: FontWeight.w600,color: SColor.textPrimary)),
            ),

            SizedBox(height: DynamicSize.small()),

            _buildLogoutButton(),
            SizedBox(height: DynamicSize.small()),
          ],
        ),
      ),
    );
  }
}

// _MoreMenuTile removed — use MoreGridTile instead.

