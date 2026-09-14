import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/const/size_const/dynamic_size.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../auth/widgets/s_full_btn.dart';
import '../../auth/widgets/s_text_field.dart';
import '../controllers/change_password_controller.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  late final ChangePasswordController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ChangePasswordController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surface,
      appBar: AppBar(
        backgroundColor: SColor.surface,
        title: Text(
          'Change Password',
          style: STextTheme.headLine().copyWith(color: SColor.textPrimary),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: DynamicSize.horizontalLarge()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: DynamicSize.large()),
            Text(
              'Update your account password',
              style: STextTheme.subHeadLine().copyWith(
                color: SColor.textSecondary,
              ),
            ),
            SizedBox(height: DynamicSize.large()),
            STextField(
              labelText: 'Current Password',
              hintText: 'Enter current password',
              obscureText: true,
              controller: controller.oldPasswordController,
              suffixIcon: Icon(Icons.visibility_off, color: SColor.borderColor),
              changedSuffixIcon:
                  Icon(Icons.visibility, color: SColor.textPrimary),
            ),
            SizedBox(height: DynamicSize.medium()),
            STextField(
              labelText: 'New Password',
              hintText: 'Enter new password',
              obscureText: true,
              controller: controller.newPasswordController,
              suffixIcon: Icon(Icons.visibility_off, color: SColor.borderColor),
              changedSuffixIcon:
                  Icon(Icons.visibility, color: SColor.textPrimary),
            ),
            SizedBox(height: DynamicSize.medium()),
            STextField(
              labelText: 'Confirm New Password',
              hintText: 'Re-enter new password',
              obscureText: true,
              controller: controller.confirmPasswordController,
              suffixIcon: Icon(Icons.visibility_off, color: SColor.borderColor),
              changedSuffixIcon:
                  Icon(Icons.visibility, color: SColor.textPrimary),
            ),
            Obx(() {
              if (controller.fieldError.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: EdgeInsets.only(top: DynamicSize.small()),
                child: Text(
                  controller.fieldError.value,
                  style: TextStyle(color: SColor.error, fontSize: 12),
                ),
              );
            }),
            SizedBox(height: DynamicSize.medium()),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: controller.suggestStrongPassword,
                icon: Icon(Icons.auto_fix_high, color: SColor.primary, size: 18),
                label: Text(
                  'Suggest Strong Password',
                  style: STextTheme.subHeadLine().copyWith(
                    color: SColor.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Obx(() {
              if (!controller.showSuggestedPassword.value) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: EdgeInsets.only(bottom: DynamicSize.medium()),
                child: Text(
                  'A strong password has been filled in both new password fields.',
                  style: STextTheme.subHeadLine().copyWith(
                    fontSize: 12,
                    color: Colors.green.shade700,
                  ),
                ),
              );
            }),
            Obx(
              () => SFullBtn(
                text: controller.isLoading.value
                    ? 'Updating...'
                    : 'Change Password',
                onPressed: () {
                  if (!controller.isLoading.value) {
                    controller.changePassword();
                  }
                },
              ),
            ),
            SizedBox(height: DynamicSize.large()),
          ],
        ),
      ),
    );
  }
}
