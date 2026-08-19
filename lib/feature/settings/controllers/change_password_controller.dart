import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../core/const/string_const/api_endpoint.dart';
import '../../../core/local_storage/user_status.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../../core/utils/password_generator.dart';
import '../../../routing/route_name.dart';

class ChangePasswordController extends GetxController {
  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final RxBool isLoading = false.obs;
  final RxString fieldError = ''.obs;
  final RxBool showSuggestedPassword = false.obs;

  void suggestStrongPassword() {
    final password = PasswordGenerator.generateStrongPassword();
    newPasswordController.text = password;
    confirmPasswordController.text = password;
    showSuggestedPassword.value = true;
    fieldError.value = '';
  }

  Future<void> changePassword() async {
    if (isLoading.value) return;

    final oldPassword = oldPasswordController.text;
    final newPassword = newPasswordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (oldPassword.trim().isEmpty) {
      fieldError.value = 'Current password is required';
      SSnackbar.showError(fieldError.value);
      return;
    }

    if (newPassword.isEmpty) {
      fieldError.value = 'New password is required';
      SSnackbar.showError(fieldError.value);
      return;
    }

    if (newPassword != confirmPassword) {
      fieldError.value = 'New password and confirm password do not match';
      SSnackbar.showError(fieldError.value);
      return;
    }

    fieldError.value = '';
    isLoading.value = true;

    try {
      final token = UserStatus.getAccessToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': token,
      };

      final response = await http.patch(
        Uri.parse('${APIEndpoin.baseUrl}${APIEndpoin.changePassword}'),
        headers: headers,
        body: jsonEncode({
          'old_password': oldPassword,
          'new_password': newPassword,
        }),
      );

      if (response.statusCode == 401) {
        SSnackbar.showError('Please login again');
        Get.offAllNamed(RouteNames.login);
        return;
      }

      if (response.statusCode == 400) {
        SSnackbar.showError(_extractErrorMessage(response.body));
        return;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        SSnackbar.showError('Failed to change password (${response.statusCode})');
        return;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final success = decoded['success'] == true;
      if (!success) {
        SSnackbar.showError(_extractErrorMessage(response.body));
        return;
      }

      final message =
          decoded['message'] as String? ?? 'Password changed successfully';
      clearForm();
      SSnackbar.showSuccess(message);
      Get.back();
    } catch (e) {
      SSnackbar.showError('Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  void clearForm() {
    oldPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
    fieldError.value = '';
    showSuggestedPassword.value = false;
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
    return 'Validation error';
  }

  @override
  void onClose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
