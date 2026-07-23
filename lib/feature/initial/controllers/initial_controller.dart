import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InitialController extends GetxController {
  final PageController pageController = PageController();
  var currentIndex = 0.obs;

  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  void onTap(int index) {
    if (currentIndex.value == index) return;
    pageController.jumpToPage(index);
    currentIndex.value = index;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
