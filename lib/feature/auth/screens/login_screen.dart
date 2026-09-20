import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/SColor.dart';
import '../../auth/controllers/login_controller.dart';
import '../../../core/theme/text_theme.dart';
import '../../../routing/route_name.dart';
import '../widgets/s_full_btn.dart';
import '../widgets/s_text_field.dart';
import '../../../core/universal_widgets/branding_logo.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final LoginController loginController = Get.put(LoginController());
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      backgroundColor: SColor.surface,
      // === Body === //
      body: SafeArea(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // === Logo === //
                const Padding(
                  padding: EdgeInsets.only(top: 8, bottom: 8),
                  child: Center(
                    child: BrandingLogo(size: BrandingLogoSize.authHero),
                  ),
                ),


                // === Login Form === //
                Text(
                  'Log In',
                  style: GoogleFonts.roboto(
                    fontWeight: FontWeight.w500,
                    color: SColor.textPrimary,
                    fontSize: 24.sp,
                  ),
                ),
                SizedBox(height: 7.h),
                Text(
                  'Access to your account',
                  style: STextTheme.subHeadLine(),
                ),
                SizedBox(
                  height: 28.h,
                ),

                // === Email Fields === //
                STextField(
                  labelText: 'Number',
                  hintText: 'Enter your phone number',
                  keyboardType: TextInputType.phone,
                  controller: phoneNumberController,
                  onChanged: (_) => loginController.clearError(),
                ),
                SizedBox(height: 14.h),

                // === Password Fields === //
                STextField(
                  labelText: 'Password',
                  hintText: 'Enter your password',
                  obscureText: true,
                  suffixIcon: Icon(Icons.visibility_off, color: SColor.borderColor),
                  changedSuffixIcon: Icon(Icons.visibility, color: SColor.textPrimary),
                  controller: passwordController,
                  onChanged: (_) => loginController.clearError(),
                ),
                Obx(() {
                  if (loginController.errorMessage.value.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: EdgeInsets.only(top: 12.h),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: SColor.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: SColor.error.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: SColor.error,
                            size: 18.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              loginController.errorMessage.value,
                              style: STextTheme.subHeadLine().copyWith(
                                fontSize: 13.sp,
                                color: SColor.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                SizedBox(height: 28.h),

                // === Login Button === //
                Obx(
                  () => SFullBtn(
                    text: loginController.isLoading.value ? 'Logging in...' : 'Log In',
                    onPressed: loginController.isLoading.value
                        ? null
                        : () {
                            loginController.login(
                              phoneNumberController.text,
                              passwordController.text,
                            );
                          },
                  ),
                ),

                SizedBox(height: 7.h),

                // === Forgot Password === //
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Get.toNamed(RouteNames.mailVerification);
                    },
                    child: Text(
                      'Forgot password ?',
                      style: STextTheme.subHeadLine().copyWith(fontSize: 12.sp),
                    ),
                  ),
                ),
                SizedBox(height: 14.h),

                // === Sign Up === //
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Don\'t have an account? ',
                        style: STextTheme.subHeadLine().copyWith(fontSize: 12.sp),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(RouteNames.signup);
                        },
                        child: Text(
                          'Register',
                          style: GoogleFonts.roboto(
                            color: SColor.textPrimary,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationThickness: 1,
                            decorationColor: SColor.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}






