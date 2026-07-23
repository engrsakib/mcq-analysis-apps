import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../../../core/const/string_const/api_endpoint.dart';

class AuthService {
  Future<http.Response> login(String phoneNumber, String password) async {
    return await ApiClient.post(
      'user/login', // Use the path relative to baseUrl
      body: {
        'phone_number': phoneNumber,
        'password': password,
      },
    );
  }
}
