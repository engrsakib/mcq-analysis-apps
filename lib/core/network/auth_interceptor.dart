import 'package:dio/dio.dart';

import '../local_storage/user_status.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final accessToken = UserStatus.getAccessToken();
    final refreshToken = UserStatus.getRefreshToken();

    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = accessToken;
    }
    if (refreshToken != null && refreshToken.isNotEmpty) {
      options.headers['x-refresh-token'] = refreshToken;
    }

    handler.next(options);
  }
}
