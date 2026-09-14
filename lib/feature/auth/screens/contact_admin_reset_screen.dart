import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;
import '../../../core/theme/text_theme.dart';
import '../../../core/const/string_const/image_path.dart';
import '../../../core/theme/SColor.dart';


class ContactAdminResetScreen extends StatelessWidget {
  const ContactAdminResetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surface,

      // === App Bar === //
      appBar: AppBar(
        backgroundColor: SColor.surface,
        title: const Text('Password Reset'),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 14.w,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // === Logo === //
              Center(
                  child: Image.asset(
                      'assets/branding/full_logo.png',
                      height: 200.r,
                      width: 300.r,
                      fit: BoxFit.contain,
                      cacheHeight: 600,
                      gaplessPlayback: true
                  )
              ),

              // === Title === //
              Text(
                'Reset your password',
                style: STextTheme.headLine().copyWith(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w500,
                  color: SColor.textPrimary,
                ),
              ),

              SizedBox(height: 7.h),

              // === Subtitle === //
              Text(
                'For security reasons, password reset is handled by our admin team.',
                style: STextTheme.subHeadLine(),
              ),

              SizedBox(height: 28.h),

              // === Info Box === //
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: SColor.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  'Please contact our admin using the details below to reset your password.',
                  style: STextTheme.subHeadLine().copyWith(
                    color: SColor.textPrimary,
                  ),
                ),
              ),

              SizedBox(height: 28.h),

              // === WhatsApp Card === //
              _contactCard(
                icon: Icons.facebook,
                title: 'Facebook Page',
                value: 'MCQ Analysis',
                subtitle: 'Available 9 AM – 8 PM',
                iconColor: Colors.green,
                onTap: () {
                  UrlLauncher.launchUrl(Uri.parse('https://www.facebook.com/MCQAnalysisOfficial/'),mode: UrlLauncher.LaunchMode.externalApplication);
                },
              ),


              SizedBox(height: 70.h),
            ],
          ),
        ),
      ),
    );
  }

  // === Reusable Contact Card === //
  Widget _contactCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: SColor.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: SColor.borderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 26.r,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: STextTheme.subHeadLine().copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    value,
                    style: STextTheme.subHeadLine().copyWith(
                      color: SColor.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: STextTheme.subHeadLine().copyWith(),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
