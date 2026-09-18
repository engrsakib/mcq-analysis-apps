import 'dart:convert';

import 'package:get/get.dart';

import '../../../core/local_storage/user_status.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../../routing/route_name.dart';
import '../../fcm_token_service.dart';
import '../../settings/controllers/user_info_controller.dart';
import '../services/auth_service.dart';

class LoginController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> login(String phoneNumber, String password) async {
    final trimmedPhone = phoneNumber.trim();
    final trimmedPassword = password.trim();

    if (trimmedPhone.isEmpty) {
      errorMessage.value = 'Please enter your phone number';
      return;
    }

    if (trimmedPassword.isEmpty) {
      errorMessage.value = 'Please enter your password';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response =
          await _authService.login(trimmedPhone, trimmedPassword);

      if (response.statusCode == 401) {
        errorMessage.value =
            'Invalid phone number or password. Please check and try again.';
        return;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = _extractErrorMessage(response.body);
        errorMessage.value = message;
        SSnackbar.showError(message);
        return;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        final message = _extractErrorMessage(response.body);
        errorMessage.value = message;
        return;
      }

      final result = data['data'] as Map<String, dynamic>?;
      if (result == null ||
          result['access_token'] == null ||
          result['refresh_token'] == null) {
        errorMessage.value = 'Login failed. Please try again.';
        return;
      }

      UserStatus.setAccessToken(result['access_token'] as String);
      UserStatus.setRefreshToken(result['refresh_token'] as String);
      UserStatus.setIsLoggedIn(true);

      final userInfoController = Get.put(UserInfoController());
      await userInfoController.fetchUserInfo();
      await FcmTokenService.registerForLoggedInUser();

      Get.offAllNamed(RouteNames.home);
    } catch (_) {
      errorMessage.value =
          'Something went wrong. Please check your connection and try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void clearError() {
    errorMessage.value = '';
  }

  String _extractErrorMessage(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final errors = decoded['errorMessages'] as List<dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final first = errors.first as Map<String, dynamic>;
        final message = first['message'];
        if (message is String && message.isNotEmpty) return message;
      }
      final message = decoded['message'];
      if (message is String && message.isNotEmpty) return message;
    } catch (_) {}
    return 'Login failed. Please try again.';
  }
}
