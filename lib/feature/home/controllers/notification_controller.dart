import 'dart:convert';

import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:http/http.dart' as http;
import 'package:mcqanalysis/core/const/string_const/api_endpoint.dart';
import 'package:mcqanalysis/feature/settings/controllers/user_info_controller.dart';

class NotificationController extends GetxController {


  final UserInfoController userInfoController = Get.put(UserInfoController());

  Future<void> sendTokenOnServer(String token) async {
    final userID = userInfoController.userInfoList.first.id;
    try{
      final response = await http.post(
        Uri.parse('${APIEndpoin.baseUrl}/users/save-token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'token': token,
          'userId': userID,
        }),
      );

      print("Send token response: ${response.statusCode} ${response.body}");

      if (response.statusCode == 200) {
        print("Token sent to server successfully");
      } else {
        print("Failed to send token to server: ${response.statusCode}");
      }

    }catch(e){
      print("Error sending token to server: $e");
    }
  }


}