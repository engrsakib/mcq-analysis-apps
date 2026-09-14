import 'package:dio/dio.dart';

import '../const/string_const/api_endpoint.dart';
import '../local_storage/user_status.dart';
import 'session_manager.dart';

class TokenRefreshInterceptor extends QueuedInterceptor {
  TokenRefreshInterceptor(this._dio, this._dioAuthFree);

  final Dio _dio;
  final Dio _dioAuthFree;

  static const _retriedKey = 'retried';

  static final _noRefreshPaths = <String>{
    APIEndpoin.refreshToken,
    'user/login',
    'user',
    'user/verify',
    'user/resend-otp',
    APIEndpoin.forgetPasswordUser,
    APIEndpoin.otpVerify,
    APIEndpoin.resetPassword,
  };

  Future<void>? _refreshFuture;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    if (statusCode != 401) {
      handler.next(err);
      return;
    }

    final path = _normalizePath(err.requestOptions.path);
    if (_shouldSkipRefresh(path)) {
      handler.next(err);
      return;
    }

    if (err.requestOptions.extra[_retriedKey] == true) {
      SessionManager.logoutToLogin();
      handler.next(err);
      return;
    }

    final refreshed = await _refreshTokens();
    if (!refreshed) {
      SessionManager.logoutToLogin();
      handler.next(err);
      return;
    }

    try {
      final response = await _retryRequest(err.requestOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _shouldSkipRefresh(String path) {
    if (_noRefreshPaths.contains(path)) return true;
    if (path.startsWith('forget-password/')) return true;
    if (path.startsWith('otp/validate/')) return true;
    return false;
  }

  String _normalizePath(String path) {
    var normalized = path.trim();
    if (normalized.startsWith('/')) {
      normalized = normalized.substring(1);
    }
    return normalized;
  }

  Future<bool> _refreshTokens() async {
    if (_refreshFuture != null) {
      try {
        await _refreshFuture;
        return _hasValidAccessToken();
      } catch (_) {
        return false;
      }
    }

    final storedRefresh = UserStatus.getRefreshToken();
    if (storedRefresh == null || storedRefresh.isEmpty) {
      return false;
    }

    _refreshFuture = _performRefresh(storedRefresh);
    try {
      await _refreshFuture;
      return _hasValidAccessToken();
    } catch (_) {
      return false;
    } finally {
      _refreshFuture = null;
    }
  }

  Future<void> _performRefresh(String refreshToken) async {
    final response = await _dioAuthFree.post<Map<String, dynamic>>(
      APIEndpoin.refreshToken,
      data: {'refresh_token': refreshToken},
    );

    final status = response.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Refresh token request failed',
      );
    }

    final body = response.data;
    if (body == null || body['success'] != true) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Invalid refresh response',
      );
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Missing token data in refresh response',
      );
    }

    final accessToken = data['access_token'] as String?;
    final newRefreshToken = data['refresh_token'] as String?;

    if (accessToken == null ||
        accessToken.isEmpty ||
        newRefreshToken == null ||
        newRefreshToken.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Incomplete token pair in refresh response',
      );
    }

    UserStatus.setAccessToken(accessToken);
    UserStatus.setRefreshToken(newRefreshToken);
    UserStatus.setIsLoggedIn(true);
  }

  bool _hasValidAccessToken() {
    final token = UserStatus.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<Response<dynamic>> _retryRequest(RequestOptions requestOptions) {
    final options = Options(
      method: requestOptions.method,
      headers: Map<String, dynamic>.from(requestOptions.headers),
      responseType: requestOptions.responseType,
      contentType: requestOptions.contentType,
      followRedirects: requestOptions.followRedirects,
      validateStatus: requestOptions.validateStatus,
      receiveTimeout: requestOptions.receiveTimeout,
      sendTimeout: requestOptions.sendTimeout,
      extra: Map<String, dynamic>.from(requestOptions.extra)
        ..[_retriedKey] = true,
    );

    final accessToken = UserStatus.getAccessToken();
    final refreshToken = UserStatus.getRefreshToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers?['Authorization'] = accessToken;
    }
    if (refreshToken != null && refreshToken.isNotEmpty) {
      options.headers?['x-refresh-token'] = refreshToken;
    }

    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      cancelToken: requestOptions.cancelToken,
      onReceiveProgress: requestOptions.onReceiveProgress,
      onSendProgress: requestOptions.onSendProgress,
      options: options,
    );
  }
}
