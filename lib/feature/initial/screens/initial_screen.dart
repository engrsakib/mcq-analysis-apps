import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/SColor.dart';
import '../../exam/screens/exam_screen.dart';
import '../../exam/screens/subjective_exam_screen.dart';
import '../../guidance/screens/guidance_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../home/screens/study_plan_screen.dart';
import '../widgets/more_tab_shell.dart';
import '../controllers/initial_controller.dart';
import '../../exam/controllers/subjective_exams_controller.dart';
import '../../announcements/controllers/announcement_controller.dart';

class InitialScreen extends StatelessWidget {
  InitialScreen({super.key}) {
    Get.put(SubjectiveExamsController());
    Get.put(AnnouncementController());
  }

  final InitialController controller = Get.put(InitialController());

  final List<Widget> _screens = [
    const HomeScreen(),
    const ExamScreen(isGoBack: false),
    const SubjectiveExamScreen(isGoBack: false),
    StudyPlanScreen(isGoBack: false),
    GuidanceScreen(),
    const MoreTabShell(),
  ];

  final List<NavigationItem> _navigationItems = const [
    NavigationItem(icon: Icons.home_rounded, label: 'Home'),
    NavigationItem(icon: Icons.quiz_rounded, label: 'Exam'),
    NavigationItem(icon: Icons.fact_check_rounded, label: 'Sub. Model Test'),
    NavigationItem(icon: Icons.menu_book, label: 'Study Plan'),
    NavigationItem(icon: Icons.video_library_rounded, label: 'Guidance'),
    NavigationItem(icon: Icons.apps_rounded, label: 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: controller.pageController,
        physics: const BouncingScrollPhysics(),
        onPageChanged: controller.onPageChanged,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: SColor.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              _navigationItems.length,
              (index) => _buildNavigationItem(index),
            ),
          )),
        ),
      ),
    );
  }

  Widget _buildNavigationItem(int index) {
    final item = _navigationItems[index];
    final bool isActive = index == controller.currentIndex.value;

    return Expanded(
      child: InkWell(
        onTap: () => controller.onTap(index),
        borderRadius: BorderRadius.circular(12),
        splashColor: Colors.white.withOpacity(0.2),
        highlightColor: Colors.white.withOpacity(0.1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 26,
              color: isActive ? Colors.white : Colors.white70,
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: isActive ? 12 : 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? Colors.white : Colors.white70,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class NavigationItem {
  final IconData icon;
  final String label;

  const NavigationItem({
    required this.icon,
    required this.label,
  });
}
