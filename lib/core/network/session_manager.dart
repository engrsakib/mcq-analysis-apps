import 'package:get/get.dart';

import '../../routing/route_name.dart';
import '../local_storage/user_status.dart';
import '../universal_widgets/s_snackbar.dart';

class SessionManager {
  SessionManager._();

  static bool _isLoggingOut = false;

  static void logoutToLogin({String? message, bool showMessage = true}) {
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    UserStatus.clearUserData();

    if (showMessage) {
      SSnackbar.showError(
        message ?? 'Session expired. Please login to continue.',
      );
    }

    if (Get.currentRoute != RouteNames.login) {
      Get.offAllNamed(RouteNames.login);
    }

    _isLoggingOut = false;
  }
}
