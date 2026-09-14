import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/const/string_const/image_path.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/s_full_btn.dart';
import '../widgets/s_text_field.dart';

class MailVerificationScreen extends StatelessWidget {
  MailVerificationScreen({super.key});

  final ForgotPasswordController controller =
      Get.put(ForgotPasswordController());
  final TextEditingController phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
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
                'Reset your password',
                style: STextTheme.headLine().copyWith(
                  fontWeight: FontWeight.w500,
                  color: SColor.textPrimary,
                  fontSize: 24.sp,
                ),
              ),
              SizedBox(height: 7.h),
              Text(
                'Enter your mobile number to receive an otp',
                style: STextTheme.subHeadLine(),
              ),
              SizedBox(height: 28.h),
              STextField(
                hintText: 'Mobile number',
                keyboardType: TextInputType.phone,
                controller: phoneController,
              ),
              SizedBox(height: 28.h),
              Obx(
                () => SFullBtn(
                  text: controller.isLoading.value ? 'Sending...' : 'Send OTP',
                  onPressed: controller.isLoading.value
                      ? null
                      : () => controller.sendOtp(phoneController.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
