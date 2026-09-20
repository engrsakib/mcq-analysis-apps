import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import 'leaderboard_user_avatar.dart';

class LeaderboardRankCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final bool isCurrentUser;

  const LeaderboardRankCard({
    super.key,
    required this.user,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final rank = user['rank'];
    final isCheater = rank?.toString().toLowerCase() == 'cheater' ||
        user['is_cheated'] == true;
    final rankLabel = isCheater
        ? 'Cheater'
        : rank == null
            ? 'Unranked'
            : rank.toString();

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? SColor.primary.withOpacity(0.08)
            : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isCurrentUser
              ? SColor.primary
              : SColor.borderColor.withOpacity(0.6),
          width: isCurrentUser ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isCurrentUser
                ? SColor.primary.withOpacity(0.12)
                : Colors.black.withOpacity(0.04),
            blurRadius: 10.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44.w,
            child: Text(
              isCheater ? 'Cheater' : rankLabel,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isCheater ? 10.sp : 15.sp,
                fontWeight: FontWeight.w800,
                color: isCheater
                    ? SColor.error
                    : (isCurrentUser ? SColor.primary : SColor.textSecondary),
              ),
            ),
          ),
          LeaderboardUserAvatar(user: user, radius: 22.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user['student_name']?.toString() ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: STextTheme.subHeadLine().copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: SColor.textPrimary,
                        ),
                      ),
                    ),
                    if (isCurrentUser)
                      Container(
                        margin: EdgeInsets.only(left: 6.w),
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: SColor.primary,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          'You',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  'Score: ${user['score'] ?? 0}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: SColor.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: SColor.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              '${user['score'] ?? 0}',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: SColor.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
