import 'package:get/get.dart';
import '../../feature/auth/controllers/login_controller.dart';
import '../../feature/auth/services/auth_service.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthService>(() => AuthService());
    Get.lazyPut<LoginController>(() => LoginController());
  }
}
