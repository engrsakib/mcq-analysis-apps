import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../core/theme/SColor.dart';

class LeaderboardUserAvatar extends StatelessWidget {
  final Map<String, dynamic> user;
  final double radius;
  final Color? borderColor;
  final double borderWidth;

  const LeaderboardUserAvatar({
    super.key,
    required this.user,
    this.radius = 22,
    this.borderColor,
    this.borderWidth = 2,
  });

  String? get _imageUrl {
    final image = user['image'] ?? user['student_image'] ?? user['profile_image'];
    if (image == null) return null;
    final url = image.toString().trim();
    return url.isNotEmpty ? url : null;
  }

  String get _initial {
    final name = user['student_name']?.toString().trim() ?? '';
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _imageUrl;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor ?? SColor.primary.withOpacity(0.3),
          width: borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: SColor.primary.withOpacity(0.12),
        backgroundImage:
            imageUrl != null ? NetworkImage(imageUrl) : null,
        child: imageUrl == null
            ? Text(
                _initial,
                style: TextStyle(
                  color: SColor.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: radius * 0.65,
                ),
              )
            : null,
      ),
    );
  }
}
