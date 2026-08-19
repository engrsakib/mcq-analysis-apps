import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/const/string_const/image_path.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../routing/route_name.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/s_full_btn.dart';
import '../widgets/s_text_field.dart';

class UpdatePasswordScreen extends StatelessWidget {
  UpdatePasswordScreen({super.key});

  final ForgotPasswordController controller =
      Get.find<ForgotPasswordController>();

  @override
  Widget build(BuildContext context) {
    if (!controller.otpVerified.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.currentRoute == RouteNames.passwordReset) {
          Get.offNamed(RouteNames.mailVerification);
        }
      });
    }

    return Scaffold(
      backgroundColor: SColor.surface,
      appBar: AppBar(
        backgroundColor: SColor.surface,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image(
                  width: 100.r,
                  image: const AssetImage(ImagePath.logo),
                ),
              ),
              SizedBox(height: 28.h),
              Text(
                'Set new password',
                style: STextTheme.headLine().copyWith(
                  fontWeight: FontWeight.w500,
                  color: SColor.textPrimary,
                  fontSize: 24.sp,
                ),
              ),
              SizedBox(height: 7.h),
              Text(
                'Create a strong password for your account',
                style: STextTheme.subHeadLine(),
              ),
              SizedBox(height: 28.h),
              STextField(
                labelText: 'New password',
                hintText: 'Enter your new password',
                obscureText: true,
                controller: controller.newPasswordController,
                suffixIcon: Icon(Icons.visibility_off, color: SColor.borderColor),
                changedSuffixIcon:
                    Icon(Icons.visibility, color: SColor.textPrimary),
              ),
              SizedBox(height: 14.h),
              STextField(
                labelText: 'Confirm password',
                hintText: 'Re-enter your new password',
                obscureText: true,
                controller: controller.confirmPasswordController,
                suffixIcon: Icon(Icons.visibility_off, color: SColor.borderColor),
                changedSuffixIcon:
                    Icon(Icons.visibility, color: SColor.textPrimary),
              ),
              SizedBox(height: 12.h),
              Text(
                '8–15 characters, 1 uppercase, 1 number, 1 special (@\$!%*?&)',
                style: STextTheme.subHeadLine().copyWith(
                  fontSize: 12.sp,
                  color: SColor.textSecondary,
                ),
              ),
              SizedBox(height: 28.h),
              Obx(
                () => SFullBtn(
                  text: controller.isLoading.value
                      ? 'Updating...'
                      : 'Update password',
                  onPressed: controller.isLoading.value
                      ? null
                      : controller.resetPassword,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
