import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:sms_autofill/sms_autofill.dart';
import '../../../core/const/string_const/image_path.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../routing/route_name.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/s_full_btn.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with CodeAutoFill {
  late final ForgotPasswordController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<ForgotPasswordController>();

    if (controller.phoneNumber.value.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offNamed(RouteNames.mailVerification);
      });
      return;
    }

    listenForCode();
    SmsAutoFill().getAppSignature.then((_) {});
  }

  @override
  void codeUpdated() {
    final receivedCode = code;
    if (receivedCode == null || receivedCode.length != 6) return;

    controller.otpController.text = receivedCode;
    controller.verifyOtp(receivedCode);
  }

  @override
  void dispose() {
    cancel();
    super.dispose();
  }

  PinTheme _pinTheme() {
    return PinTheme(
      width: 48.w,
      height: 52.h,
      textStyle: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
        color: SColor.textPrimary,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: SColor.borderColor),
      ),
    );
  }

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
                'Verify OTP',
                style: STextTheme.headLine().copyWith(
                  fontWeight: FontWeight.w500,
                  color: SColor.textPrimary,
                  fontSize: 24.sp,
                ),
              ),
              SizedBox(height: 7.h),
              Obx(
                () => Text(
                  'Code sent to ${controller.maskedPhone}',
                  style: STextTheme.subHeadLine(),
                ),
              ),
              SizedBox(height: 28.h),
              Center(
                child: Pinput(
                  length: 6,
                  controller: controller.otpController,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  defaultPinTheme: _pinTheme(),
                  focusedPinTheme: _pinTheme().copyWith(
                    decoration: _pinTheme().decoration?.copyWith(
                          border: Border.all(color: SColor.primary, width: 2),
                        ),
                  ),
                  onCompleted: controller.verifyOtp,
                ),
              ),
              SizedBox(height: 20.h),
              Obx(
                () {
                  if (controller.isRateLimited.value) {
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Text(
                        'You have used all ${ForgotPasswordController.maxOtpAttempts} attempts. You can try again in ${controller.formattedResetTime}.',
                        textAlign: TextAlign.center,
                        style: STextTheme.subHeadLine().copyWith(
                          fontSize: 13.sp,
                          color: Colors.red.shade700,
                        ),
                      ),
                    );
                  }

                  return Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: SColor.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: SColor.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${controller.remainingAttempts.value} of ${ForgotPasswordController.maxOtpAttempts} OTP attempts remaining',
                          textAlign: TextAlign.center,
                          style: STextTheme.subHeadLine().copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: SColor.textPrimary,
                          ),
                        ),
                        if (controller.resetSecondsRemaining.value > 0) ...[
                          SizedBox(height: 4.h),
                          Text(
                            'Limit resets in ${controller.formattedResetTime}',
                            textAlign: TextAlign.center,
                            style: STextTheme.subHeadLine().copyWith(
                              fontSize: 12.sp,
                              color: SColor.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
              SizedBox(height: 12.h),
              Obx(
                () => Center(
                  child: controller.canResend
                      ? TextButton(
                          onPressed: controller.isLoading.value
                              ? null
                              : controller.resendOtp,
                          child: Text(
                            'Resend OTP',
                            style: GoogleFonts.roboto(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: SColor.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        )
                      : Text(
                          'Resend OTP in ${controller.formattedCountdown}',
                          style: STextTheme.subHeadLine().copyWith(
                            fontSize: 13.sp,
                            color: SColor.textSecondary,
                          ),
                        ),
                ),
              ),
              SizedBox(height: 28.h),
              Obx(
                () => SFullBtn(
                  text: controller.isLoading.value ? 'Verifying...' : 'Verify OTP',
                  onPressed: controller.isLoading.value
                      ? null
                      : () => controller.verifyOtp(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
