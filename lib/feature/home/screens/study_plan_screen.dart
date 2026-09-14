import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../../auth/widgets/s_text_field.dart';
import '../controllers/study_plan_controller.dart';
import '../widgets/study_plan_card.dart';
import 'package:url_launcher/url_launcher.dart';

class StudyPlanScreen extends StatelessWidget {
  bool? isGoBack;
  StudyPlanScreen({
    this.isGoBack = true,
    super.key
  });

  final StudyPlanController controller = Get.put(StudyPlanController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.background,
      appBar: isGoBack == true
          ? SAppBar(title: 'Study Plans')
          : AppBar(
        backgroundColor: SColor.primary,
        title: Text('Study Plans',style: TextStyle(
          color:Colors.white,
          fontSize: 20.sp,
          fontWeight: FontWeight.w500,
        )),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: EdgeInsets.all(14.w),
        child: Column(
          children: [
            STextField(
              labelText: 'Search Study Plan',
              hintText: 'Enter plan name',
              onChanged: (val) => controller.searchPlans(val),
            ),
            SizedBox(height: 16.h),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                } else if (controller.studyPlans.isEmpty) {
                  return const Center(child: Text("No study plans found"));
                } else {
                  return ListView.builder(
                    itemCount: controller.studyPlans.length,
                    itemBuilder: (context, index) {
                      final plan = controller.studyPlans[index];
                      return StudyPlanCard(
                        plan: plan,
                        onTap: () async {
                          final url = plan.studyPlanUrl;
                          if (await canLaunchUrl(Uri.parse(url))) {
                            await launchUrl(Uri.parse(url));
                          } else {
                            Get.snackbar('Error', 'Cannot open study plan link');
                          }
                        },
                      );
                    },
                  );
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}