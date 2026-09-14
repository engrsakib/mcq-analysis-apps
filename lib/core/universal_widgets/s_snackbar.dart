import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SSnackbar {

  static void showSuccess(String message,
      {Duration? duration}) {
    _show(message, backgroundColor: Colors.green[700], duration: duration);
  }

  static void showError(String message,
      {Duration? duration}) {
    _show(message, backgroundColor: Colors.red[700], duration: duration);
  }

  static void showInfo(BuildContext context, String message,
      {Duration? duration}) {
    _show(message, backgroundColor: Colors.blue[700], duration: duration);
  }

  static void _show(String message,
      {Color? backgroundColor, Duration? duration}) {
    final snack = SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white)),
      backgroundColor: backgroundColor ?? Colors.black87,
      duration: duration ?? const Duration(seconds: 1),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
    ScaffoldMessenger.of(Get.context!).removeCurrentSnackBar();
    ScaffoldMessenger.of(Get.context!).showSnackBar(snack);
  }
}