import 'package:flutter/material.dart';
// Note: Ensure these imports match your project structure
import '../../../core/const/size_const/dynamic_size.dart';
import '../../../core/const/text_const/terms_privacy_text.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';

class TermsAndPrivacyPolicyScreen extends StatelessWidget {
  const TermsAndPrivacyPolicyScreen({super.key});

  Widget sectionTitle(BuildContext context, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: STextTheme.subHeadLine().copyWith(
            color: SColor.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: DynamicSize.small()),
      ],
    );
  }

  Widget sectionBody(BuildContext context, String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: STextTheme.subHeadLine().copyWith(
            color: SColor.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
        SizedBox(height: DynamicSize.large()),
        Divider(
          color: SColor.borderColor,
          thickness: 1.2,
        ),
        SizedBox(height: DynamicSize.large()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surface,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60),
        child: SAppBar(
          title: 'Terms & Privacy Policy',
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(DynamicSize.large()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              TermsPrivacyText.title,
              style: STextTheme.headLine().copyWith(
                color: SColor.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: DynamicSize.small()),
            Text(
              TermsPrivacyText.lastUpdated,
              style: STextTheme.subHeadLine().copyWith(
                color: SColor.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: DynamicSize.large()),
            Divider(color: SColor.borderColor, thickness: 2),
            SizedBox(height: DynamicSize.large()),

            sectionTitle(context, '1. Overview'),
            sectionBody(context, TermsPrivacyText.overview),

            sectionTitle(context, '2. Content Accuracy & Disclaimer'),
            sectionBody(context, TermsPrivacyText.disclaimer),

            sectionTitle(context, '3. Educational Resources'),
            sectionBody(context, TermsPrivacyText.resources),

            sectionTitle(context, '4. Information We Collect'),
            sectionBody(context, TermsPrivacyText.infoCollect),

            sectionTitle(context, '5. Usage of Information'),
            sectionBody(context, TermsPrivacyText.infoUse),

            sectionTitle(context, '6. User Responsibility'),
            sectionBody(context, TermsPrivacyText.userResponsibility),

            sectionTitle(context, '7. Data Security'),
            sectionBody(context, TermsPrivacyText.dataSecurity),

            sectionTitle(context, '8. Third-Party Links'),
            sectionBody(context, TermsPrivacyText.thirdParty),

            sectionTitle(context, '9. Updates to Terms'),
            sectionBody(context, TermsPrivacyText.policyUpdates),

            sectionTitle(context, '10. Contact Us'),
            sectionBody(context, TermsPrivacyText.contactUs),
          ],
        ),
      ),
    );
  }
}