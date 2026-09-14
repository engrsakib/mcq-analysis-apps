import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mcqanalysis/feature/settings/controllers/user_info_controller.dart';
import '../../../core/const/size_const/dynamic_size.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../auth/widgets/s_full_btn.dart';
import '../../auth/widgets/s_text_field.dart';
import 'change_password_screen.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  late final UserInfoController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(UserInfoController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surface,
      appBar: AppBar(
        backgroundColor: SColor.surface,
        title: Text(
          'Update Profile',
          style: STextTheme.headLine().copyWith(color: SColor.textPrimary),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding:
        EdgeInsets.symmetric(horizontal: DynamicSize.horizontalLarge()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: DynamicSize.large()),

            /// ================= PROFILE IMAGE =================
            Center(
              child: Obx(() {
                ImageProvider? imageProvider;

                // Picked image
                if (controller.imagePath.value.isNotEmpty) {
                  imageProvider = FileImage(File(controller.imagePath.value));
                }
                // Network image
                else if (controller.userInfoList.isNotEmpty &&
                    controller.userInfoList.first.image.isNotEmpty) {
                  imageProvider =
                      NetworkImage(controller.userInfoList.first.image);
                }

                return GestureDetector(
                  onTap: () => controller.pickImage(),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: imageProvider,
                    child: const Align(
                      alignment: Alignment.bottomRight,
                      child: Icon(Icons.camera_alt),
                    ),
                  ),
                );
              }),
            ),

            SizedBox(height: DynamicSize.large()),

            /// ================= NAME FIELD =================
            STextField(
              labelText: 'Name',
              hintText: 'Enter your full name',
              keyboardType: TextInputType.name,
              controller: controller.nameController.value,
            ),

            SizedBox(height: DynamicSize.medium()),

            /// ================= PHONE FIELD =================
            STextField(
              labelText: 'Number',
              hintText: 'Enter your phone number',
              keyboardType: TextInputType.phone,
              controller: controller.phoneController.value,
            ),

            SizedBox(height: DynamicSize.medium()),

            TextButton.icon(
              onPressed: () => Get.to(() => const ChangePasswordScreen()),
              icon: Icon(Icons.lock_outline, color: SColor.primary),
              label: Text(
                'Change Password',
                style: STextTheme.subHeadLine().copyWith(
                  color: SColor.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            SizedBox(height: DynamicSize.large()),
            Obx(() {
              return SFullBtn(
                text: controller.isLoading.value
                    ? 'Updating...'
                    : 'Update Profile',
                onPressed: (){
                  if (!controller.isLoading.value) {
                    controller.updateUserInfo();
                  }
                }
              );
            }),
          ],
        ),
      ),
    );
  }
}