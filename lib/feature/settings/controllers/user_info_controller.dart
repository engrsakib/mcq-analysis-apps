import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:mcqanalysis/core/universal_widgets/s_snackbar.dart';
import 'package:mcqanalysis/feature/auth/screens/login_screen.dart';
import '../../../core/network/api_client.dart';
import '../models/user_info_model.dart';

class UserInfoController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<UserInfoModel> userInfoList = <UserInfoModel>[].obs;

  RxString imagePath = ''.obs;

  // Reactive TextEditingControllers
  Rx<TextEditingController> nameController = TextEditingController().obs;
  Rx<TextEditingController> phoneController = TextEditingController().obs;

  @override
  void onInit() {
    fetchUserInfo();
    super.onInit();
  }

  // Pick image from gallery
  Future<void> pickImage() async {
    ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    imagePath.value = image?.path ?? '';
  }

  Future<void> fetchUserInfo() async {
    try {
      final response = await ApiClient.get('user/auth');

      print("Fetch user info response: ${response.statusCode} ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        final List<dynamic> data = [responseData['data']];
        userInfoList.value =
            data.map((e) => UserInfoModel.fromJson(e)).toList();

        // Set controllers with fetched data
        if (userInfoList.isNotEmpty) {
          nameController.value.text = userInfoList.first.name ?? '';
          phoneController.value.text = userInfoList.first.phoneNumber ?? '';
        }
      } else {
        Get.offAll(LoginScreen());
        print('Failed to load user info. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching user info: $e');
    }
  }

  // Update user info
  Future<void> updateUserInfo() async {
    isLoading.value = true;

    try {
      String name = nameController.value.text.trim();
      String phone = phoneController.value.text.trim();
      String image = imagePath.value;
      
      // Upload image on imagbb
      if (image.isNotEmpty) {
        final imageUploadResponse = await http.post(
          Uri.parse('https://api.imgbb.com/1/upload?key=25f7ec13667154d681a4bab3c0728544'),
          body: {
            'image': base64Encode(File(image).readAsBytesSync()),
          },
        );

        if (imageUploadResponse.statusCode == 200) {
          final imageUrl = jsonDecode(imageUploadResponse.body)['data']['url'];

          print("Image uploaded successfully: $imageUrl");

          image = imageUrl;
        } else {
          print("Image upload failed: ${imageUploadResponse.statusCode} ${imageUploadResponse.body}");
          image = ''; // Reset image if upload fails
        }
      }

      final response = await ApiClient.patch(
        'user/self',
        body: {
          'name': name,
          'phone_number': phone,
          'image': image,
        },
      );

      print("Update response status: ${response.statusCode} ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        fetchUserInfo();
        SSnackbar.showSuccess('Profile updated successfully');
        // Reset picked image
        imagePath.value = '';
        Get.back();
      }
    } catch (e) {
      print("Error updating profile: $e");
    } finally {
      isLoading.value = false;
    }
  }
}