import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/const/string_const/image_path.dart';
import '../../../core/theme/SColor.dart';
import '../../auth/controllers/login_controller.dart';
import '../../../core/theme/text_theme.dart';
import '../../../routing/route_name.dart';
import '../widgets/s_full_btn.dart';
import '../widgets/s_text_field.dart';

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


                // === Login Form === //
                Text(
                  'LOGIN',
                  style: STextTheme.headLine().copyWith(fontWeight: FontWeight.w500, color: SColor.textPrimary, fontSize: 24.sp),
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
                ),
                SizedBox(height: 28.h),

                // === Login Button === //
                Obx(
                    (){
                      return SFullBtn(
                        text: loginController.isLoading.value ? 'Login....' : 'Login',
                        onPressed: () {
                          String phoneNumber = phoneNumberController.text.trim();
                          String password = passwordController.text.trim();
                          loginController.login(phoneNumber, password);
                        },
                      );
                    }
                ),

                SizedBox(height: 7.h),

                // === Forgot Password === //
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Get.toNamed(RouteNames.contactWithAdmin);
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
                          'Sign Up',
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






