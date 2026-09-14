import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:mcqanalysis/core/const/string_const/api_endpoint.dart';
import '../../settings/controllers/user_info_controller.dart';
import '../models/notification_model.dart';

class NotificationController extends GetxController {
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications({String? userId}) async {
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      // Replace with your actual userId source (e.g. from AuthController)
      final uid = userId ?? _getCurrentUserId();
      final uri = Uri.parse('${APIEndpoin.baseUrl}/notifications?userId=$uid');

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['success'] == true) {
          final list = (body['data'] as List)
              .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
              .toList();
          notifications.assignAll(list);
        } else {
          _setError(body['message'] as String? ?? 'Failed to load notifications');
        }
      } else {
        _setError('Server error: ${response.statusCode}');
      }
    } catch (e) {
      _setError('Could not connect. Please check your internet.');
    } finally {
      isLoading.value = false;
    }
  }

  void _setError(String message) {
    hasError.value = true;
    errorMessage.value = message;
  }

  // Replace this with however you store the logged-in userId
  String _getCurrentUserId() {
    // Example: return Get.find<AuthController>().userId;
    final UserInfoController userInfoController = Get.find<UserInfoController>();
    final userID = userInfoController.userInfoList.first.id.toString();
    return userID;
  }
}