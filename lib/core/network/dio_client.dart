import 'package:dio/dio.dart';

import '../const/string_const/api_endpoint.dart';
import 'auth_interceptor.dart';
import 'token_refresh_interceptor.dart';

class DioClient {
  DioClient._() {
    _dioAuthFree = _createBaseDio();
    _dio = _createBaseDio();
    _dio.interceptors.addAll([
      AuthInterceptor(),
      TokenRefreshInterceptor(_dio, _dioAuthFree),
    ]);
  }

  static final DioClient instance = DioClient._();

  late final Dio _dio;
  late final Dio _dioAuthFree;

  Dio get dio => _dio;

  Dio get dioAuthFree => _dioAuthFree;

  Dio _createBaseDio() {
    return Dio(
      BaseOptions(
        baseUrl: APIEndpoin.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }
}
