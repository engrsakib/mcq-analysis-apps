import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../core/const/string_const/api_endpoint.dart';

class AuthService {
  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<http.Response> login(String phoneNumber, String password) async {
    return http.post(
      Uri.parse(APIEndpoin.login),
      headers: _headers,
      body: jsonEncode({
        'phone_number': phoneNumber.trim(),
        'password': password,
      }),
    );
  }

  Future<http.Response> sendForgotPasswordOtp(String phoneNumber) async {
    return http.post(
      Uri.parse('${APIEndpoin.baseUrl}${APIEndpoin.forgetPasswordUser}'),
      headers: _headers,
      body: jsonEncode({'phone_number': phoneNumber.trim()}),
    );
  }

  Future<http.Response> verifyForgotPasswordOtp(
    String phoneNumber,
    int otp,
  ) async {
    return http.post(
      Uri.parse('${APIEndpoin.baseUrl}${APIEndpoin.otpVerify}'),
      headers: _headers,
      body: jsonEncode({
        'phone_number': phoneNumber.trim(),
        'otp': otp,
      }),
    );
  }

  Future<http.Response> resetPassword(
    String phoneNumber,
    String password,
  ) async {
    return http.patch(
      Uri.parse('${APIEndpoin.baseUrl}${APIEndpoin.resetPassword}'),
      headers: _headers,
      body: jsonEncode({
        'phone_number': phoneNumber.trim(),
        'password': password,
      }),
    );
  }

  Future<http.Response> fetchOtpRateLimitConfig() async {
    return http.get(
      Uri.parse('${APIEndpoin.baseUrl}${APIEndpoin.otpRateLimitConfig}'),
      headers: _headers,
    );
  }
}
