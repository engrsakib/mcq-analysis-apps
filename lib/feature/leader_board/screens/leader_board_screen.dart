import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../auth/widgets/s_text_field.dart';
import '../../exam/controllers/exams_controller.dart';
import '../../initial/controllers/initial_controller.dart';
import '../coltrollers/leaderboard_controller.dart';
import '../widgets/leaderboard_exam_picker.dart';
import '../widgets/leaderboard_podium.dart';
import '../widgets/leaderboard_rank_card.dart';

class LeaderBoardScreen extends StatefulWidget {
  final bool embedded;

  const LeaderBoardScreen({super.key, this.embedded = false});

  @override
  State<LeaderBoardScreen> createState() => _LeaderBoardScreenState();
}

class _LeaderBoardScreenState extends State<LeaderBoardScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final LeaderBoardController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(LeaderBoardController());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.embedded) {
      Get.find<InitialController>().closeLeaderboard();
    } else {
      Get.back();
    }
  }

  int _parseRank(dynamic rank) {
    if (rank is int) return rank;
    if (rank is num) return rank.toInt();
    return int.tryParse(rank?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic>? _userByRank(
    List<Map<String, dynamic>> list,
    int rank,
  ) {
    for (final user in list) {
      if (_parseRank(user['rank']) == rank) return user;
    }
    return null;
  }

  bool _isCurrentUser(
    Map<String, dynamic> user,
    LeaderBoardController controller,
  ) {
    final current = controller.currentUser.value;
    if (current == null) return false;
    return user['student_phone'] == current['student_phone'];
  }

  List<Map<String, dynamic>> _remainingUsers(
    List<Map<String, dynamic>> list,
    LeaderBoardController controller,
  ) {
    final currentPhone = controller.currentUser.value?['student_phone'];
    return list.where((user) {
      if (_parseRank(user['rank']) <= 3) return false;
      if (currentPhone != null && user['student_phone'] == currentPhone) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final examsController = Get.find<ExamsController>();

    return Scaffold(
      backgroundColor: SColor.surface,
      body: Column(
        children: [
          _buildGradientHeader(context),
          _buildFilters(controller, examsController),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.leaderboardList.isEmpty &&
                  controller.currentUser.value == null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: SColor.primary),
                      SizedBox(height: 16.h),
                      Text(
                        'Loading rankings…',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: SColor.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (controller.leaderboardList.isEmpty &&
                  controller.currentUser.value == null &&
                  !controller.showNoPersonalResultHint) {
                return _buildEmptyState(
                  message: controller.loadMessage.value,
                );
              }

              final list = controller.leaderboardList;
              final currentPhone =
                  controller.currentUser.value?['student_phone']?.toString();
              final hasPodiumUsers =
                  list.any((u) => _parseRank(u['rank']) <= 3);
              final remaining = _remainingUsers(list, controller);
              final showCurrentUserSection =
                  controller.currentUser.value != null;
              final showNoResultHint = controller.showNoPersonalResultHint;

              return RefreshIndicator(
                color: SColor.primary,
                onRefresh: controller.fetchLeaderBoard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (hasPodiumUsers)
                      SliverToBoxAdapter(
                        child: LeaderboardPodium(
                          firstPlace: _userByRank(list, 1),
                          secondPlace: _userByRank(list, 2),
                          thirdPlace: _userByRank(list, 3),
                          currentUserPhone: currentPhone,
                        ),
                      ),
                    if (showCurrentUserSection)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Position',
                                style: STextTheme.headLine().copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              LeaderboardRankCard(
                                user: controller.currentUser.value!,
                                isCurrentUser: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (showNoResultHint)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Position',
                                style: STextTheme.headLine().copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              _buildNoPersonalResultCard(),
                            ],
                          ),
                        ),
                      ),
                    if (remaining.isNotEmpty)
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index == 0) {
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: Text(
                                    'All Rankings',
                                    style: STextTheme.headLine().copyWith(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                );
                              }

                              final user = remaining[index - 1];
                              return LeaderboardRankCard(
                                user: user,
                                isCurrentUser: _isCurrentUser(user, controller),
                              );
                            },
                            childCount: remaining.length + 1,
                          ),
                        ),
                      ),
                    if (!hasPodiumUsers &&
                        remaining.isEmpty &&
                        !showCurrentUserSection &&
                        !showNoResultHint)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildEmptyState(),
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E5248),
            SColor.primary,
            Color(0xFF3D8A78),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(8.w, 8.h, 16.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: _handleBack,
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Icon(Icons.emoji_events_rounded,
                          color: const Color(0xFFFFD700), size: 28.r),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Leaderboard',
                            style: STextTheme.headLine().copyWith(
                              color: Colors.white,
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'See how you rank among peers',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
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

  Widget _buildFilters(
    LeaderBoardController controller,
    ExamsController examsController,
  ) {
    return Transform.translate(
      offset: Offset(0, -18.h),
      child: Container(
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Find exam',
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: SColor.textSecondary,
            ),
          ),
          SizedBox(height: 10.h),
          STextField(
            labelText: 'Search Exam',
            hintText: 'Enter exam name',
            controller: _searchController,
            onChanged: examsController.searchExams,
          ),
          SizedBox(height: 14.h),
          LeaderboardExamPicker(
            searchController: _searchController,
            onSearchChanged: examsController.searchExams,
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildNoPersonalResultCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: SColor.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: SColor.primary.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.person_outline_rounded, color: SColor.primary, size: 28.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'You have not submitted this exam yet, so there is no rank for you on this leaderboard.',
              style: TextStyle(
                fontSize: 13.sp,
                height: 1.35,
                color: SColor.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({String? message}) {
    final subtitle = message?.trim().isNotEmpty == true
        ? message!.trim()
        : 'Select an exam or check back after results are published.';

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.leaderboard_outlined,
                size: 72.r, color: SColor.textSecondary.withOpacity(0.35)),
            SizedBox(height: 16.h),
            Text(
              'No leaderboard data yet',
              style: STextTheme.subHeadLine().copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: SColor.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: SColor.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
