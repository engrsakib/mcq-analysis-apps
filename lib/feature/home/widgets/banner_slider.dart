import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/const/string_const/app_links.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../exam/screens/exam_screen.dart';
import '../../exam/screens/subjective_exam_screen.dart';
import '../../initial/controllers/initial_controller.dart';

class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key});

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  int _currentBannerIndex = 0;
  final PageController _bannerController = PageController();
  Timer? _timer;

  final List<String> bannerImages = [
    'assets/banner/1.png',
    'assets/banner/2.png',
    'assets/banner/3.png',
  ];

  static const String _thirdBannerUrl = AppLinks.booksStore;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 2), (Timer timer) {
      if (_bannerController.hasClients) {
        if (_currentBannerIndex < bannerImages.length - 1) {
          _currentBannerIndex++;
        } else {
          _currentBannerIndex = 0;
        }

        _bannerController.animateToPage(
          _currentBannerIndex,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeIn,
        );
      }
    });
  }

  Future<void> _onBannerTap(int index) async {
    switch (index) {
      case 0:
        if (Get.isRegistered<InitialController>()) {
          Get.find<InitialController>().onTap(InitialController.examTabIndex);
        } else {
          Get.to(() => const ExamScreen());
        }
        break;
      case 1:
        Get.to(() => const SubjectiveExamScreen());
        break;
      case 2:
        final uri = Uri.tryParse(_thirdBannerUrl);
        if (uri != null && await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          SSnackbar.showError('Could not open the link.');
        }
        break;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  static const double _horizontalPadding = 16;
  static const double _aspectRatio = 16 / 9;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bannerWidth = constraints.maxWidth - (_horizontalPadding * 2);
        final bannerHeight = bannerWidth / _aspectRatio;

        return SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: bannerHeight,
                child: PageView.builder(
                  controller: _bannerController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentBannerIndex = index;
                    });
                  },
                  itemCount: bannerImages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _horizontalPadding,
                      ),
                      child: GestureDetector(
                        onTap: () => _onBannerTap(index),
                        child: Container(
                          width: double.infinity,
                          height: bannerHeight,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: SColor.borderColor.withValues(alpha: 0.65),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: SColor.primary.withValues(alpha: 0.04),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              bannerImages[index],
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  bannerImages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentBannerIndex == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentBannerIndex == index
                          ? SColor.primary
                          : SColor.borderColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
