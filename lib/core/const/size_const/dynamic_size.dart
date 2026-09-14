import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class DynamicSize {
  static double screenHeight() =>
      MediaQuery.of(Get.context!).size.height;

  static double screenWidth() =>
      MediaQuery.of(Get.context!).size.width;

  // Predefined sizes for padding, margin, etc.
  static double small() => screenHeight() * 0.01;
  static double medium() => screenHeight() * 0.02;
  static double large() => screenHeight() * 0.04;
  static double extraLarge() => screenHeight() * 0.1;

  static double horizontalSmall() => screenWidth() * 0.01;
  static double horizontalMedium() => screenWidth() * 0.02;
  static double horizontalLarge() => screenWidth() * 0.04;
  static double horizontalExtraLarge() => screenWidth() * 0.1;
}