import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:url_launcher/url_launcher.dart' as UrlLauncher;
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/branding_logo.dart';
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
        title: const Text('Contact us'),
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
              const Padding(
                padding: EdgeInsets.only(top: 8, bottom: 8),
                child: Center(
                  child: BrandingLogo(size: BrandingLogoSize.authHero),
                ),
              ),

              // === Title === //
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Contact our support team',
                  maxLines: 1,
                  softWrap: false,
                  style: STextTheme.headLine().copyWith(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w500,
                    color: SColor.textPrimary,
                  ),
                ),
              ),

              SizedBox(height: 7.h),

              // === Subtitle === //
              Text(
                'Need help with your account, exam, result, or app experience? We are here to help.',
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
                  'Choose a contact option below and send us your question. Our team will get back to you as soon as possible.',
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

              SizedBox(height: 14.h),

              _contactCard(
                icon: Icons.email_outlined,
                title: 'Email support',
                value: 'mcqanalysis@gmail.com',
                subtitle: 'Tap to send us an email',
                iconColor: SColor.primary,
                onTap: () {
                  UrlLauncher.launchUrl(
                    Uri(
                      scheme: 'mailto',
                      path: 'mcqanalysis@gmail.com',
                    ),
                  );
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
