import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import 'leaderboard_user_avatar.dart';

class LeaderboardPodium extends StatelessWidget {
  final Map<String, dynamic>? firstPlace;
  final Map<String, dynamic>? secondPlace;
  final Map<String, dynamic>? thirdPlace;
  final String? currentUserPhone;

  const LeaderboardPodium({
    super.key,
    required this.firstPlace,
    required this.secondPlace,
    required this.thirdPlace,
    this.currentUserPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 20.h),
      padding: EdgeInsets.fromLTRB(12.w, 20.h, 12.w, 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: SColor.primary.withOpacity(0.08),
            blurRadius: 20.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: _PodiumSlot(
              user: secondPlace,
              rank: 2,
              podiumHeight: 72.h,
              accentColor: const Color(0xFFC0C0C0),
              currentUserPhone: currentUserPhone,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: _PodiumSlot(
              user: firstPlace,
              rank: 1,
              podiumHeight: 96.h,
              accentColor: const Color(0xFFFFD700),
              isWinner: true,
              currentUserPhone: currentUserPhone,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: _PodiumSlot(
              user: thirdPlace,
              rank: 3,
              podiumHeight: 60.h,
              accentColor: const Color(0xFFCD7F32),
              currentUserPhone: currentUserPhone,
            ),
          ),
        ],
      ),
    );
  }
}

class _PodiumSlot extends StatelessWidget {
  final Map<String, dynamic>? user;
  final int rank;
  final double podiumHeight;
  final Color accentColor;
  final bool isWinner;
  final String? currentUserPhone;

  const _PodiumSlot({
    required this.user,
    required this.rank,
    required this.podiumHeight,
    required this.accentColor,
    this.isWinner = false,
    this.currentUserPhone,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = user != null &&
        currentUserPhone != null &&
        user!['student_phone'] == currentUserPhone;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isWinner)
          Icon(Icons.workspace_premium_rounded,
              color: accentColor, size: 28.r)
        else
          SizedBox(height: 28.r),
        SizedBox(height: 6.h),
        if (user != null) ...[
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              LeaderboardUserAvatar(
                user: user!,
                radius: isWinner ? 34.r : 28.r,
                borderColor: isWinner ? accentColor : accentColor.withOpacity(0.8),
                borderWidth: isWinner ? 3 : 2,
              ),
              if (isCurrent)
                Positioned(
                  right: -2.w,
                  top: -2.h,
                  child: Container(
                    padding: EdgeInsets.all(3.r),
                    decoration: const BoxDecoration(
                      color: SColor.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.person, color: Colors.white, size: 10.r),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            user!['student_name']?.toString() ?? '—',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: STextTheme.subHeadLine().copyWith(
              fontSize: isWinner ? 12.sp : 11.sp,
              fontWeight: FontWeight.w700,
              color: SColor.textPrimary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '${user!['score'] ?? 0} pts',
            style: TextStyle(
              fontSize: isWinner ? 13.sp : 11.sp,
              fontWeight: FontWeight.w800,
              color: SColor.primary,
            ),
          ),
        ] else ...[
          CircleAvatar(
            radius: isWinner ? 34.r : 28.r,
            backgroundColor: SColor.surface,
            child: Icon(Icons.person_outline,
                color: SColor.textSecondary.withOpacity(0.4), size: 24.r),
          ),
          SizedBox(height: 8.h),
          Text(
            '—',
            style: TextStyle(fontSize: 11.sp, color: SColor.textSecondary),
          ),
        ],
        SizedBox(height: 10.h),
        Container(
          height: podiumHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                accentColor.withOpacity(0.35),
                accentColor.withOpacity(0.15),
              ],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
            border: Border.all(color: accentColor.withOpacity(0.45)),
          ),
          alignment: Alignment.center,
          child: Text(
            rank.toString(),
            style: TextStyle(
              fontSize: isWinner ? 28.sp : 22.sp,
              fontWeight: FontWeight.w900,
              color: accentColor.withOpacity(0.85),
            ),
          ),
        ),
      ],
    );
  }
}
