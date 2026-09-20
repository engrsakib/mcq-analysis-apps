import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/universal_widgets/branding_logo.dart';
import '../../../core/theme/SColor.dart';
import '../../auth/controllers/signup_controller.dart';
import '../../../core/theme/text_theme.dart';
import '../widgets/s_full_btn.dart';
import '../widgets/s_text_field.dart';

class SignupScreen extends StatelessWidget {
  SignupScreen({super.key});

  final SignupController controller = Get.put(SignupController());

  @override
  Widget build(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    final TextEditingController retypePasswordController = TextEditingController();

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
              const Padding(
                padding: EdgeInsets.only(top: 8, bottom: 8),
                child: Center(
                  child: BrandingLogo(size: BrandingLogoSize.authHero),
                ),
              ),

              // === Login Form === //
              Text(
                'Register',
                style: GoogleFonts.roboto(
                  fontWeight: FontWeight.w500,
                  color: SColor.textPrimary,
                  fontSize: 24.sp,
                ),
              ),
              SizedBox(height: 7.h),
              Text(
                'Create an account to continue!',
                style: STextTheme.subHeadLine(),
              ),
              SizedBox(
                height: 28.h,
              ),

              // === Name Field === //
              STextField(
                labelText: 'Name',
                hintText: 'Enter your full name',
                keyboardType: TextInputType.name,
                controller: nameController,
              ),
              SizedBox(height: 14.h),

              // === Number Field === //
              STextField(
                labelText: 'Number',
                hintText: 'Enter your phone number',
                keyboardType: TextInputType.name,
                controller: phoneController,
              ),
              SizedBox(height: 14.h),

              // === Password Fields === //
              STextField(
                labelText: 'Password',
                hintText: 'Enter your password',
                obscureText: true,
                controller: passwordController,
                suffixIcon: Icon(Icons.visibility_off, color: SColor.borderColor),
                changedSuffixIcon: Icon(Icons.visibility, color: SColor.textPrimary),
              ),
              SizedBox(height: 14.h),
              STextField(
                labelText: 'Retype Password',
                hintText: 'Re-enter your password',
                obscureText: true,
                controller: retypePasswordController,
                suffixIcon: Icon(Icons.visibility_off, color: SColor.borderColor),
                changedSuffixIcon: Icon(Icons.visibility, color: SColor.textPrimary),
              ),
              SizedBox(height: 28.h),

              // === Login Button === //
              Obx(
                  (){
                    return SFullBtn(
                      text: controller.isLoading.value ? 'Registering...' : 'Register',
                      onPressed: () {
                        if(!controller.isLoading.value){
                          controller.signUp(
                            nameController.text.trim(),
                            phoneController.text.trim(),
                            passwordController.text.trim(),
                            retypePasswordController.text.trim(),
                          );
                        }
                      },
                    );
                  }
              ),


              SizedBox(height: 14.h),

              // === Sign Up === //
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: STextTheme.subHeadLine().copyWith(fontSize: 12.sp),
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Text(
                        'Log In',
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
    );
  }
}






