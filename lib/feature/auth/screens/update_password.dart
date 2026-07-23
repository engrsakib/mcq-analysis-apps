import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/const/string_const/image_path.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../widgets/s_full_btn.dart';
import '../widgets/s_text_field.dart';

class UpdatePasswordScreen extends StatelessWidget {
  const UpdatePasswordScreen({super.key});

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

              // === Title === //
              Text(
                'Update password',
                style: STextTheme.headLine().copyWith(fontWeight: FontWeight.w500, color: SColor.textPrimary, fontSize: 24.sp),
              ),
              SizedBox(height: 7.h),
              Text(
                'Enter your new password',
                style: STextTheme.subHeadLine(),
              ),
              SizedBox(
                height: 28.h,
              ),

              // === Fields === //
              STextField(
                labelText: 'New Password',
                hintText: 'Enter your new password',
                obscureText: true,
              ),
              SizedBox(height: 14.h),
              STextField(
                labelText: 'Confirm Password',
                hintText: 'Re-enter your new password',
                obscureText: true,
              ),

              SizedBox(height: 28.h),

              // === Button === //
              SFullBtn(
                text: 'Update',
                onPressed: () {
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
