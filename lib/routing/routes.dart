import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mcqanalysis/routing/route_name.dart';
import '../feature/auth/screens/contact_admin_reset_screen.dart';
import '../feature/auth/screens/login_screen.dart';
import '../feature/auth/screens/mail_verification_screen.dart';
import '../feature/auth/screens/otp_verification_screen.dart';
import '../feature/auth/screens/signup_screen.dart';
import '../feature/auth/screens/update_password.dart';
import '../feature/initial/controllers/initial_controller.dart';
import '../feature/initial/screens/initial_screen.dart';
import '../feature/legal/screens/terms_privacy_screen.dart';
import '../feature/settings/screens/activity_log_screen.dart';
import '../feature/settings/screens/settings_screen.dart';
import 'bindings/auth_binding.dart';
class Routes{
  static final List<GetPage> pages = [
    GetPage(name: RouteNames.login, page: () => LoginScreen(), binding: AuthBinding()),
    GetPage(name: RouteNames.signup, page: () => SignupScreen()),
    GetPage(
      name: RouteNames.mailVerification,
      page: () => MailVerificationScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: RouteNames.otpVerification,
      page: () => const OtpVerificationScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: RouteNames.passwordReset,
      page: () => UpdatePasswordScreen(),
      binding: AuthBinding(),
    ),


    GetPage(name: RouteNames.home, page: () => InitialScreen()),
    GetPage(name: RouteNames.profile, page: () => SettingsScreen()),
    GetPage(name: RouteNames.tramsAndPrivacy, page: () => TermsAndPrivacyPolicyScreen()),
    GetPage(name: RouteNames.activityLog, page: () => const ActivityLogScreen()),

    GetPage(
      name: RouteNames.leaderboard,
      page: () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.isRegistered<InitialController>()) {
            Get.find<InitialController>().openLeaderboard();
          } else {
            Get.offAllNamed(RouteNames.home);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Get.find<InitialController>().openLeaderboard();
            });
          }
        });
        return InitialScreen();
      },
    ),


    GetPage(name: RouteNames.contactWithAdmin, page: () => ContactAdminResetScreen()),
  ];

}
