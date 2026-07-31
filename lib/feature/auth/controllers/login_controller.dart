import 'package:get/get.dart';
import 'dart:convert';
import '../../../core/local_storage/user_status.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../../routing/route_name.dart';
import '../services/auth_service.dart';
import '../../settings/controllers/user_info_controller.dart';

class LoginController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  var isLoading = false.obs;
  var errorMessage = ''.obs;

  Future<void> login(String phoneNumber, String password) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _authService.login(phoneNumber, password);

      final data = jsonDecode(response.body);
      final result = data['data'];

      UserStatus.setAccessToken(result['access_token']);
      UserStatus.setRefreshToken(result['refresh_token']);
      UserStatus.setIsLoggedIn(true);
      
      // Initialize and fetch user data immediately
      final UserInfoController userInfoController = Get.put(UserInfoController());
      await userInfoController.fetchUserInfo();
      
      Get.offAllNamed(RouteNames.home);
    } catch (e) {
      // General error handling - in a production app, inspect the error details
      SSnackbar.showError(
        'An error occurred during login. Please check your credentials and try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }
}