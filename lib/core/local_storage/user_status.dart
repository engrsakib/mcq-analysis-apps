import 'package:get_storage/get_storage.dart';

class UserStatus {
  static const String userName = 'Test User';

  // Access and Refresh Tokens
  static void setAccessToken(String token) {
    final box = GetStorage();
    box.write('accessToken', token);
  }
  static String? getAccessToken() {
    final box = GetStorage();
    return box.read('accessToken');
  }

  static void setRefreshToken(String token) {
    final box = GetStorage();
    box.write('refreshToken', token);
  }
  static String? getRefreshToken() {
    final box = GetStorage();
    return box.read('refreshToken');
  }

  static void setIsLoggedIn(bool status) {
    final box = GetStorage();
    box.write('isLoggedIn', status);
  }

  static bool getIsLoggedIn() {
    final box = GetStorage();
    return box.read('isLoggedIn') ?? false;
  }

  // Remove all user data
  static void clearUserData() {
    final box = GetStorage();
    box.erase();
  }
}