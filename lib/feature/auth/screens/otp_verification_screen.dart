import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/const/string_const/image_path.dart';
import '../../../core/theme/SColor.dart';
import '../../../routing/route_name.dart';
import '../../auth/widgets/s_otp_field.dart';
import '../../../core/theme/text_theme.dart';
import '../widgets/s_full_btn.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: SColor.surface,

      // === App Bar === //
      appBar: AppBar(
        backgroundColor: SColor.surface,
      ),

      // === Body === //
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // === Logo === //
              Center(
                child: Image(
                  width: 100.r,
                  image: AssetImage(ImagePath.logo),
                ),
              ),
              SizedBox(
                height: 28.h,
              ),

              // === Login Form === //
              Text(
                'Reset your password',
                style: STextTheme.headLine().copyWith(fontWeight: FontWeight.w500, color: SColor.textPrimary, fontSize: 24.sp),
              ),
              SizedBox(height: 7.h),
              Text(
                'We’ll send you an OTP to reset your password',
                style: STextTheme.subHeadLine(),
              ),
              SizedBox(
                height: 28.h,
              ),

              // === OTP Field === //
              SOTPField(
                length: 5,
                controller: TextEditingController(),
              ),

              SizedBox(height: 28.h),

              // === Login Button === //
              SFullBtn(
                text: 'Verify',
                onPressed: () {
                  Get.toNamed(RouteNames.passwordReset);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}






