import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import '../../../core/const/string_const/api_endpoint.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';

class AuthService {
  Dio get _dio => DioClient.instance.dioAuthFree;

  Future<http.Response> login(String phoneNumber, String password) async {
    try {
      final response = await _dio.post<dynamic>(
        'user/login',
        data: {
          'phone_number': phoneNumber.trim(),
          'password': password,
        },
      );
      return ApiClient.fromDioResponse(response);
    } on DioException catch (e) {
      if (e.response != null) {
        return ApiClient.fromDioResponse(e.response!);
      }
      rethrow;
    }
  }

  Future<http.Response> sendForgotPasswordOtp(String phoneNumber) async {
    return _post(APIEndpoin.forgetPasswordUser, {
      'phone_number': phoneNumber.trim(),
    });
  }

  Future<http.Response> verifyForgotPasswordOtp(
    String phoneNumber,
    int otp,
  ) async {
    return _post(APIEndpoin.otpVerify, {
      'phone_number': phoneNumber.trim(),
      'otp': otp,
    });
  }

  Future<http.Response> resetPassword(
    String phoneNumber,
    String password,
  ) async {
    try {
      final response = await _dio.patch<dynamic>(
        APIEndpoin.resetPassword,
        data: {
          'phone_number': phoneNumber.trim(),
          'password': password,
        },
      );
      return ApiClient.fromDioResponse(response);
    } on DioException catch (e) {
      if (e.response != null) {
        return ApiClient.fromDioResponse(e.response!);
      }
      rethrow;
    }
  }

  Future<http.Response> fetchOtpRateLimitConfig() async {
    try {
      final response = await _dio.get<dynamic>(APIEndpoin.otpRateLimitConfig);
      return ApiClient.fromDioResponse(response);
    } on DioException catch (e) {
      if (e.response != null) {
        return ApiClient.fromDioResponse(e.response!);
      }
      rethrow;
    }
  }

  Future<http.Response> _post(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await _dio.post<dynamic>(endpoint, data: body);
      return ApiClient.fromDioResponse(response);
    } on DioException catch (e) {
      if (e.response != null) {
        return ApiClient.fromDioResponse(e.response!);
      }
      rethrow;
    }
  }
}
