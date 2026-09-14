import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/universal_widgets/s_snackbar.dart';
import '../../../core/utils/password_validator.dart';
import '../../../routing/route_name.dart';
import '../services/auth_service.dart';

class ForgotPasswordController extends GetxController {
  static const int otpDurationSeconds = 300;
  static const int defaultMaxOtpAttempts = 3;

  final AuthService _authService = Get.find<AuthService>();

  final TextEditingController otpController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final RxBool isLoading = false.obs;
  final RxInt secondsRemaining = 0.obs;
  final RxInt maxOtpAttempts = defaultMaxOtpAttempts.obs;
  final RxInt remainingAttempts = defaultMaxOtpAttempts.obs;
  final RxInt resetSecondsRemaining = 0.obs;
  final RxString phoneNumber = ''.obs;
  final RxBool otpVerified = false.obs;
  final RxBool isRateLimited = false.obs;

  Timer? _countdownTimer;
  Timer? _resetCountdownTimer;

  bool get canResend =>
      secondsRemaining.value <= 0 && !isLoading.value && !isRateLimited.value;

  int get usedAttempts => maxOtpAttempts.value - remainingAttempts.value;

  String get formattedCountdown {
    final minutes = (secondsRemaining.value ~/ 60).toString().padLeft(2, '0');
    final seconds = (secondsRemaining.value % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get maskedPhone {
    final phone = phoneNumber.value.trim();
    if (phone.length < 4) return phone;
    return '${phone.substring(0, 2)}***${phone.substring(phone.length - 2)}';
  }

  String get formattedResetTime {
    final total = resetSecondsRemaining.value;
    if (total <= 0) return 'soon';

    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;

    if (hours >= 1) {
      return '$hours hour${hours == 1 ? '' : 's'}';
    }

    if (minutes >= 1) {
      return '$minutes minute${minutes == 1 ? '' : 's'}';
    }

    return '$total second${total == 1 ? '' : 's'}';
  }

  @override
  void onInit() {
    super.onInit();
    fetchOtpRateLimitConfig();
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    _resetCountdownTimer?.cancel();
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void startCountdown() {
    _countdownTimer?.cancel();
    secondsRemaining.value = otpDurationSeconds;

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value <= 1) {
        secondsRemaining.value = 0;
        timer.cancel();
        return;
      }
      secondsRemaining.value -= 1;
    });
  }

  void _startResetCountdown(DateTime resetAt) {
    _resetCountdownTimer?.cancel();

    void updateRemaining() {
      final diff = resetAt.difference(DateTime.now());
      resetSecondsRemaining.value = diff.isNegative ? 0 : diff.inSeconds;
      if (resetSecondsRemaining.value <= 0) {
        isRateLimited.value = false;
        remainingAttempts.value = maxOtpAttempts.value;
        _resetCountdownTimer?.cancel();
      }
    }

    updateRemaining();
    _resetCountdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => updateRemaining(),
    );
  }

  void _applyRateLimitData(Map<String, dynamic>? data) {
    if (data == null) return;

    final maxAttempts = data['maxAttempts'];
    if (maxAttempts is int && maxAttempts > 0) {
      maxOtpAttempts.value = maxAttempts;
    }

    final attempts = data['remainingAttempts'];
    if (attempts is int) {
      remainingAttempts.value = attempts;
      isRateLimited.value = attempts <= 0;
    }

    final resetIn = data['resetIn'] as String?;
    final resetAt = resetIn == null ? null : DateTime.tryParse(resetIn)?.toLocal();
    if (resetAt != null) {
      _startResetCountdown(resetAt);
    }
  }

  Future<void> fetchOtpRateLimitConfig() async {
    try {
      final response = await _authService.fetchOtpRateLimitConfig();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = decoded['data'];
      if (data is! Map<String, dynamic>) return;

      final maxAttempts = data['maxAttempts'];
      if (maxAttempts is int && maxAttempts > 0) {
        maxOtpAttempts.value = maxAttempts;
        if (remainingAttempts.value > maxAttempts) {
          remainingAttempts.value = maxAttempts;
        }
      }
    } catch (_) {}
  }

  Future<void> sendOtp(String phone) async {
    final trimmedPhone = phone.trim();

    if (trimmedPhone.isEmpty) {
      SSnackbar.showError('Please enter your mobile number');
      return;
    }

    if (trimmedPhone.length < 10) {
      SSnackbar.showError('Please enter a valid mobile number');
      return;
    }

    isLoading.value = true;

    try {
      final response = await _authService.sendForgotPasswordOtp(trimmedPhone);

      if (response.statusCode == 404) {
        SSnackbar.showError(_extractErrorMessage(response.body));
        return;
      }

      if (response.statusCode == 429) {
        _applyRateLimitData(_extractRateLimitData(response.body));
        SSnackbar.showError(_formatRateLimitMessage(response.body));
        return;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        SSnackbar.showError(_extractErrorMessage(response.body));
        return;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (decoded['success'] != true) {
        SSnackbar.showError(_extractErrorMessage(response.body));
        return;
      }

      _applyRateLimitData(decoded['data'] as Map<String, dynamic>?);

      phoneNumber.value = trimmedPhone;
      otpVerified.value = false;
      otpController.clear();
      startCountdown();

      final message = decoded['message'] as String? ??
          'Verification code sent to your phone number';
      SSnackbar.showSuccess(message);

      if (Get.currentRoute != RouteNames.otpVerification) {
        Get.toNamed(RouteNames.otpVerification);
      }
    } catch (_) {
      SSnackbar.showError('Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    if (!canResend) return;
    await sendOtp(phoneNumber.value);
  }

  Future<void> verifyOtp([String? code]) async {
    final otpText = (code ?? otpController.text).trim();

    if (phoneNumber.value.isEmpty) {
      SSnackbar.showError('Phone number is missing. Please start again.');
      Get.offNamed(RouteNames.mailVerification);
      return;
    }

    if (otpText.length != 6) {
      SSnackbar.showError('Please enter the 6-digit OTP');
      return;
    }

    final otpValue = int.tryParse(otpText);
    if (otpValue == null) {
      SSnackbar.showError('Please enter a valid OTP');
      return;
    }

    isLoading.value = true;

    try {
      final response = await _authService.verifyForgotPasswordOtp(
        phoneNumber.value,
        otpValue,
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        SSnackbar.showError(_extractErrorMessage(response.body));
        return;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (decoded['success'] != true) {
        SSnackbar.showError(_extractErrorMessage(response.body));
        return;
      }

      otpVerified.value = true;
      _countdownTimer?.cancel();
      secondsRemaining.value = 0;

      final message = decoded['message'] as String? ??
          'OTP verified successfully';
      SSnackbar.showSuccess(message);
      Get.toNamed(RouteNames.passwordReset);
    } catch (_) {
      SSnackbar.showError('Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resetPassword() async {
    if (!otpVerified.value) {
      SSnackbar.showError('Please verify OTP before resetting your password');
      Get.offNamed(RouteNames.mailVerification);
      return;
    }

    final newPassword = newPasswordController.text;
    final confirmPassword = confirmPasswordController.text;

    // Allow any password the user wants. Only require that confirm matches.
    if (newPassword.isEmpty) {
      SSnackbar.showError('Please enter a new password');
      return;
    }

    if (newPassword != confirmPassword) {
      SSnackbar.showError('New password and confirm password do not match');
      return;
    }

    isLoading.value = true;

    try {
      final response = await _authService.resetPassword(
        phoneNumber.value,
        newPassword,
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        SSnackbar.showError(_extractErrorMessage(response.body));
        return;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (decoded['success'] != true) {
        SSnackbar.showError(_extractErrorMessage(response.body));
        return;
      }

      final message = decoded['message'] as String? ??
          'Password reset successfully. Please login.';
      SSnackbar.showSuccess(message);
      Get.offAllNamed(RouteNames.login);
    } catch (_) {
      SSnackbar.showError('Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  String _formatRateLimitMessage(String body) {
    try {
      final data = _extractRateLimitData(body);
      final resetIn = data?['resetIn'] as String?;

      if (resetIn != null) {
        final resetAt = DateTime.tryParse(resetIn)?.toLocal();
        if (resetAt != null) {
          final remaining = resetAt.difference(DateTime.now());
          if (!remaining.isNegative) {
            final hours = remaining.inHours;
            if (hours >= 1) {
              return 'You have used all ${maxOtpAttempts.value} attempts. You can try again in $hours hour${hours == 1 ? '' : 's'}.';
            }

            final minutes = remaining.inMinutes;
            if (minutes >= 1) {
              return 'You have used all ${maxOtpAttempts.value} attempts. You can try again in $minutes minute${minutes == 1 ? '' : 's'}.';
            }
          }
        }
      }
    } catch (_) {}

    return 'You have used all ${maxOtpAttempts.value} attempts. Please try again later.';
  }

  Map<String, dynamic>? _extractRateLimitData(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final data = decoded['data'];
      if (data is Map<String, dynamic>) return data;
    } catch (_) {}
    return null;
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
    return 'Request failed. Please try again.';
  }
}
