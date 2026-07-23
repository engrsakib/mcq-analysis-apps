import 'package:get/get.dart';
import 'package:mcqanalysis/routing/route_name.dart';
import '../feature/auth/screens/contact_admin_reset_screen.dart';
import '../feature/auth/screens/login_screen.dart';
import '../feature/auth/screens/mail_verification_screen.dart';
import '../feature/auth/screens/otp_verification_screen.dart';
import '../feature/auth/screens/signup_screen.dart';
import '../feature/auth/screens/update_password.dart';
import '../feature/initial/screens/initial_screen.dart';
import '../feature/leader_board/screens/leader_board_screen.dart';
import '../feature/legal/screens/terms_privacy_screen.dart';
import '../feature/settings/screens/settings_screen.dart';
import 'bindings/auth_binding.dart';

class Routes{
  static final List<GetPage> pages = [
    GetPage(name: RouteNames.login, page: () => LoginScreen(), binding: AuthBinding()),
    GetPage(name: RouteNames.signup, page: () => SignupScreen()),
    GetPage(name: RouteNames.mailVerification, page: () => MailVerificationScreen()),
    GetPage(name: RouteNames.otpVerification, page: () => OtpVerificationScreen()),
    // GetPage(name: RouteNames.passwordReset, page: () => UpdatePassword()),


    GetPage(name: RouteNames.home, page: () => InitialScreen()),
    GetPage(name: RouteNames.profile, page: () => SettingsScreen()),
    GetPage(name: RouteNames.tramsAndPrivacy, page: () => TermsAndPrivacyPolicyScreen()),

    GetPage(name: RouteNames.leaderboard, page: () => LeaderBoardScreen()),


    GetPage(name: RouteNames.contactWithAdmin, page: () => ContactAdminResetScreen()),
  ];

}
