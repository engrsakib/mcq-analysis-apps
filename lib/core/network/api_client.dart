import 'dart:convert';
import 'package:http/http.dart' as http;
import '../local_storage/user_status.dart';
import '../const/string_const/api_endpoint.dart';

class ApiClient {
  static const String baseUrl = APIEndpoin.baseUrl;

  static Map<String, String> _getHeaders() {
    final token = UserStatus.getAccessToken();
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = token;
    }
    return headers;
  }

  static Future<http.Response> get(String endpoint) async {

    // API Endpoint URL construction
    print('Making GET request to: $baseUrl$endpoint');

    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: _getHeaders(),
    );
    return _handleResponse(response);
  }

  static Future<http.Response> post(String endpoint, {dynamic body}) async {
    final url = '$baseUrl$endpoint';
    print('[ApiClient] POST => $url');
    print('[ApiClient] POST body => ${jsonEncode(body)}');

    final response = await http.post(
      Uri.parse(url),
      headers: _getHeaders(),
      body: jsonEncode(body),
    );

    print('[ApiClient] POST response => ${response.statusCode} | ${response.body}');
    return _handleResponse(response);
  }

  static Future<http.Response> patch(String endpoint, {dynamic body}) async {
    final response = await http.patch(
      Uri.parse('$baseUrl$endpoint'),
      headers: _getHeaders(),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  static http.Response _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    } else {
      // Centralized error handling
      throw Exception('API Error: ${response.statusCode} - ${response.body}');
    }
  }
}
