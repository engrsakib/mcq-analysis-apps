import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../home/widgets/home_section_widgets.dart';
import '../controllers/exam_routine_controller.dart';
import '../screens/exam_routine_screen.dart';
import 'exam_routine_card.dart';

class ExamRoutineSection extends StatelessWidget {
  const ExamRoutineSection({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      SSnackbar.showError('Cannot open exam routine link');
    }
  }

  double _carouselHeight(List items) {
    final hasThumbnail = items.any(
      (item) => item.thumbnailUrl.toString().isNotEmpty,
    );
    return hasThumbnail ? 320 : 185;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExamRoutineController>();

    return Obx(() {
      if (controller.isLoading.value && controller.examRoutines.isEmpty) {
        return SizedBox(
          height: 185,
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      if (controller.examRoutines.isEmpty) {
        return const SizedBox.shrink();
      }

      final items = controller.examRoutines
          .take(ExamRoutineController.homePreviewLimit)
          .toList();
      final carouselHeight = _carouselHeight(items);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeSectionHeader(
            title: 'Exam Routine',
            onSeeAll: () => Get.to(() => const ExamRoutineScreen()),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: CarouselSlider.builder(
              options: CarouselOptions(
                height: carouselHeight,
                autoPlay: items.length > 1,
                viewportFraction: 0.92,
                enlargeCenterPage: true,
                enableInfiniteScroll: items.length > 1,
              ),
              itemCount: items.length,
              itemBuilder: (_, index, __) {
                final routine = items[index];
                return ExamRoutineCard(
                  routine: routine,
                  onTap: () => _openUrl(routine.examRoutineUrl),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
