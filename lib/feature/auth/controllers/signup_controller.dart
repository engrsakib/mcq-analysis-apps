import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../../../core/const/string_const/api_endpoint.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../../routing/route_name.dart';

class SignupController extends GetxController {

  var isLoading = false.obs;
  var errorMessage = ''.obs;


  Future<void> signUp(
    String name,
    String phone,
    String password,
    String confirmPassword,
  ) async {
    errorMessage.value = '';

    if (name.isEmpty || phone.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      SSnackbar.showError('Please fill in all fields.');
      return;
    }

    if (password != confirmPassword) {
      SSnackbar.showError('Passwords do not match.');
      return;
    }

    isLoading.value = true;

    try {
      final response = await ApiClient.post(
        'user', // Use path relative to baseUrl
        body: {
          "name" : name,
          "phone_number" : phone,
          "password" : password,
          "role" : "customer"
        },
      );

      print('Signup Status for login: ${response.statusCode}');


      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.offAllNamed(RouteNames.login);
        SSnackbar.showSuccess(
          'Signup successful! Please log in.',
        );
      }

    } catch (e) {
      // General error handling
      print("Signup error: $e");
      SSnackbar.showError(
        'Signup failed or user already exists. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }



}