import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../leader_board/screens/leader_board_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../controllers/initial_controller.dart';

/// Keeps Settings and Leaderboard inside the More tab so the bottom nav stays visible.
class MoreTabShell extends StatelessWidget {
  const MoreTabShell({super.key});

  @override
  Widget build(BuildContext context) {
    final initialController = Get.find<InitialController>();

    return Obx(
      () => IndexedStack(
        index: initialController.showLeaderboard.value ? 1 : 0,
        children: const [
          SettingsScreen(),
          LeaderBoardScreen(embedded: true),
        ],
      ),
    );
  }
}
