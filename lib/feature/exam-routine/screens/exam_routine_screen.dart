import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../../auth/widgets/s_text_field.dart';
import '../controllers/exam_routine_controller.dart';
import '../widgets/exam_routine_card.dart';

class ExamRoutineScreen extends StatefulWidget {
  final bool isGoBack;

  const ExamRoutineScreen({super.key, this.isGoBack = true});

  @override
  State<ExamRoutineScreen> createState() => _ExamRoutineScreenState();
}

class _ExamRoutineScreenState extends State<ExamRoutineScreen> {
  late final ExamRoutineController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<ExamRoutineController>();
    _controller.fetchAllRoutines();
  }

  Future<void> _openRoutine(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Cannot open exam routine link');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.background,
      appBar: widget.isGoBack
          ? SAppBar(title: 'Exam Routines')
          : AppBar(
              backgroundColor: SColor.primary,
              title: Text(
                'Exam Routines',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              centerTitle: true,
              automaticallyImplyLeading: false,
            ),
      body: Padding(
        padding: EdgeInsets.all(14.w),
        child: Column(
          children: [
            STextField(
              labelText: 'Search Exam Routine',
              hintText: 'Enter routine title',
              onChanged: _controller.searchRoutines,
            ),
            SizedBox(height: 16.h),
            Expanded(
              child: Obx(() {
                if (_controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_controller.examRoutines.isEmpty) {
                  return const Center(child: Text('No exam routines found'));
                }

                return ListView.builder(
                  itemCount: _controller.examRoutines.length,
                  itemBuilder: (_, index) {
                    final routine = _controller.examRoutines[index];
                    return ExamRoutineCard(
                      routine: routine,
                      onTap: () => _openRoutine(routine.examRoutineUrl),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
