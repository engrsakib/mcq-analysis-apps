import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/theme/SColor.dart';
import '../../auth/widgets/s_text_field.dart';
import '../controllers/exam_solution_controller.dart';
import '../widgets/exam_solution_card.dart';
import 'package:url_launcher/url_launcher.dart';

class ExamSolutionScreen extends StatelessWidget {
  final bool? isGoBack;

  ExamSolutionScreen({this.isGoBack = true, super.key});

  final ExamSolutionController controller = Get.put(ExamSolutionController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.background,
      appBar: isGoBack == true
          ? AppBar(
              backgroundColor: SColor.primary,
              title: Text(
                'Model Test Solutions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              centerTitle: true,
              iconTheme: const IconThemeData(color: Colors.white),
            )
          : AppBar(
              backgroundColor: SColor.primary,
              title: Text(
                'Model Test Solutions',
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
              labelText: 'Search Model Test Solution',
              hintText: 'Enter solution name',
              onChanged: (val) => controller.searchExamSolutions(val),
            ),
            SizedBox(height: 16.h),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.examSolutions.isEmpty) {
                  return const Center(child: Text('No model test solutions found'));
                }
                return ListView.builder(
                  itemCount: controller.examSolutions.length,
                  itemBuilder: (context, index) {
                    final solution = controller.examSolutions[index];
                    return ExamSolutionCard(
                      solution: solution,
                      onTap: () async {
                        final url = solution.examSolutionUrl;
                        if (await canLaunchUrl(Uri.parse(url))) {
                          await launchUrl(Uri.parse(url));
                        } else {
                          Get.snackbar(
                            'Error',
                            'Cannot open model test solution link',
                          );
                        }
                      },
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
