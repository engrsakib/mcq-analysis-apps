import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import '../const/string_const/api_endpoint.dart';
import 'dio_client.dart';

class ApiClient {
  static const String baseUrl = APIEndpoin.baseUrl;

  static Dio get _dio => DioClient.instance.dio;

  static Future<http.Response> get(String endpoint) async {
    print('Making GET request to: $baseUrl$endpoint');

    try {
      final response = await _dio.get<dynamic>(endpoint);
      return _handleResponse(_toHttpResponse(response));
    } on DioException catch (e) {
      if (e.response != null) {
        return _handleResponse(_toHttpResponse(e.response!));
      }
      rethrow;
    }
  }

  static http.Response fromDioResponse(Response<dynamic> response) {
    return _toHttpResponse(response);
  }

  static Future<http.Response> post(String endpoint, {dynamic body}) async {
    final url = '$baseUrl$endpoint';
    print('[ApiClient] POST => $url');
    print('[ApiClient] POST body => ${jsonEncode(body)}');

    try {
      final response = await _dio.post<dynamic>(endpoint, data: body);
      print(
        '[ApiClient] POST response => ${response.statusCode} | ${response.data}',
      );
      return _handleResponse(_toHttpResponse(response));
    } on DioException catch (e) {
      if (e.response != null) {
        return _handleResponse(_toHttpResponse(e.response!));
      }
      rethrow;
    }
  }

  static Future<http.Response> patch(String endpoint, {dynamic body}) async {
    try {
      final response = await _dio.patch<dynamic>(endpoint, data: body);
      return _handleResponse(_toHttpResponse(response));
    } on DioException catch (e) {
      if (e.response != null) {
        return _handleResponse(_toHttpResponse(e.response!));
      }
      rethrow;
    }
  }

  static Future<Response<dynamic>> postMultipart(
    String endpoint, {
    required FormData formData,
  }) async {
    try {
      return await _dio.post<dynamic>(
        endpoint,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response!;
      }
      rethrow;
    }
  }

  static http.Response _toHttpResponse(Response<dynamic> response) {
    final statusCode = response.statusCode ?? 500;
    final body = _encodeBody(response.data);
    final headers = <String, String>{};

    response.headers.forEach((name, values) {
      if (values.isNotEmpty) {
        headers[name] = values.join(',');
      }
    });

    return http.Response(body, statusCode, headers: headers);
  }

  static String _encodeBody(dynamic data) {
    if (data == null) return '';
    if (data is String) return data;
    return jsonEncode(data);
  }

  static http.Response _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    if (response.statusCode == 401) {
      return response;
    }
    throw Exception('API Error: ${response.statusCode} - ${response.body}');
  }
}
