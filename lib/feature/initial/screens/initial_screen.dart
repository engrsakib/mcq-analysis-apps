import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/const/string_const/icon_path.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/universal_widgets/app_svg_icon.dart';
import '../../exam/screens/exam_screen.dart';
import '../../guidance/screens/books_screen.dart';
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
    StudyPlanScreen(isGoBack: false),
    BooksScreen(isGoBack: false),
    const MoreTabShell(),
  ];

  final List<NavigationItem> _navigationItems = const [
    NavigationItem(icon: Icons.home_rounded, label: 'Home'),
    NavigationItem(svgAsset: IconPath.examIcon, label: 'Exams'),
    NavigationItem(icon: Icons.menu_book, label: 'Study Plan'),
    NavigationItem(svgAsset: IconPath.bookIcon, label: 'Books'),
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
          child: Obx(() {
            final currentIndex = controller.currentIndex.value;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                _navigationItems.length,
                (index) => _buildNavigationItem(index, currentIndex),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildNavigationItem(int index, int currentIndex) {
    final item = _navigationItems[index];
    final bool isActive = index == currentIndex;

    return Expanded(
      child: InkWell(
        onTap: () => controller.onTap(index),
        borderRadius: BorderRadius.circular(12),
        splashColor: Colors.white.withOpacity(0.2),
        highlightColor: Colors.white.withOpacity(0.1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildNavIcon(item, isActive),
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

  Widget _buildNavIcon(NavigationItem item, bool isActive) {
    final color = isActive ? Colors.white : Colors.white70;

    if (item.svgAsset != null) {
      return AppSvgIcon(
        asset: item.svgAsset!,
        size: 26,
        color: color,
      );
    }

    // Direct icon references help the release icon tree-shaker retain glyphs.
    final icon = switch (item.label) {
      'Home' => Icons.home_rounded,
      'Study Plan' => Icons.menu_book,
      'More' => Icons.apps_rounded,
      _ => item.icon ?? Icons.help_outline_rounded,
    };

    return Icon(icon, size: 26, color: color);
  }
}

class NavigationItem {
  final IconData? icon;
  final String? svgAsset;
  final String label;

  const NavigationItem({
    this.icon,
    this.svgAsset,
    required this.label,
  }) : assert(icon != null || svgAsset != null);
}
