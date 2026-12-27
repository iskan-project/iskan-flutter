import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import '../storage/token_storage.dart';

/// Callback triggered when a 401 token refresh attempt fails permanently.
typedef SessionExpiredCallback = Future<void> Function();

/// Shared HTTP client for ISKAN (Web + Android/iOS).
///
/// NestJS Backend (`main.ts`) CORS requirements for Flutter Web:
/// ```ts
/// app.enableCors({
///   origin: [
///     'http://localhost:3000',
///     'http://localhost:8080',
///     /\.onrender\.com$/,
///     // Add your production Flutter Web domain here
///   ],
///   methods: ['GET', 'HEAD', 'PUT', 'PATCH', 'POST', 'DELETE', 'OPTIONS'],
///   allowedHeaders: ['Content-Type', 'Authorization'],
///   credentials: true,
/// });
/// ```
class DioClient {
  static DioClient? _instance;

  static DioClient get instance => _instance ??= DioClient._internal();

  final Dio dio;
  final Dio _refreshDio;
  final TokenStorage _tokenStorage;

  SessionExpiredCallback? onSessionExpired;
  Future<bool>? _refreshFuture;

  DioClient._internal({TokenStorage? tokenStorage})
      : _tokenStorage = tokenStorage ?? TokenStorage(),
        dio = Dio(_createBaseOptions()),
        _refreshDio = Dio(_createBaseOptions()) {
    _setupInterceptors();
  }

  factory DioClient({TokenStorage? tokenStorage}) {
    if (tokenStorage == null) {
      return instance;
    }
    return DioClient._internal(tokenStorage: tokenStorage);
  }

  static BaseOptions _createBaseOptions() {
    return BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      // Avoid setting sendTimeout on Web to prevent Dio browser warnings
      // and unnecessary handling on body-less GET/OPTIONS requests.
      sendTimeout: kIsWeb ? null : const Duration(seconds: 60),
      headers: const {'Accept': 'application/json'},
    );
  }

  static bool _isPublicAuthPath(String path) {
    return path == ApiConstants.login ||
        path == ApiConstants.register ||
        path == ApiConstants.verifyEmail ||
        path == ApiConstants.resendVerification ||
        path == ApiConstants.forgotPassword ||
        path == ApiConstants.resetPassword ||
        path == ApiConstants.refresh ||
        path == ApiConstants.logout ||
        path == ApiConstants.googleAuth;
  }

  void _setupInterceptors() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final skipAuth = options.extra['skipAuth'] == true;
          if (!skipAuth && !_isPublicAuthPath(options.path)) {
            final token = await _tokenStorage.getAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          // Only attach Content-Type when there is a non-FormData request body
          // to reduce unnecessary CORS preflight checks on simple GET requests.
          if (options.data != null &&
              options.data is! FormData &&
              !options.headers.containsKey('Content-Type')) {
            options.headers['Content-Type'] = 'application/json';
          }
          handler.next(options);
        },
        onError: (err, handler) async {
          if (kDebugMode &&
              kIsWeb &&
              err.type == DioExceptionType.connectionError) {
            debugPrint(
              '[ISKAN Web Network] Connection error for ${err.requestOptions.uri}. '
              'Check internet connectivity and NestJS CORS headers '
              '(OPTIONS, Authorization, Content-Type).',
            );
          }

          final status = err.response?.statusCode;
          final requestOptions = err.requestOptions;
          final isRetry = requestOptions.extra['isRetry'] == true;
          final skipRefresh = requestOptions.extra['skipRefresh'] == true;

          if (status == 401 &&
              !isRetry &&
              !skipRefresh &&
              requestOptions.data is! FormData &&
              !_isPublicAuthPath(requestOptions.path)) {
            final refreshed = await _refreshTokenOnce();
            if (refreshed) {
              final newAccessToken = await _tokenStorage.getAccessToken();
              final headers = Map<String, dynamic>.from(requestOptions.headers);
              if (newAccessToken != null && newAccessToken.isNotEmpty) {
                headers['Authorization'] = 'Bearer $newAccessToken';
              }

              final retryOptions = requestOptions.copyWith(
                headers: headers,
                extra: {
                  ...requestOptions.extra,
                  'isRetry': true,
                },
              );

              try {
                final response = await dio.fetch<dynamic>(retryOptions);
                return handler.resolve(response);
              } on DioException catch (retryErr) {
                return handler.next(retryErr);
              }
            }

            await _handleExpiredSession();
          }

          handler.next(err);
        },
      ),
    );
  }

  Future<bool> _refreshTokenOnce() {
    if (_refreshFuture != null) return _refreshFuture!;
    _refreshFuture = _performRefresh();
    return _refreshFuture!;
  }

  Future<bool> _performRefresh() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      final res = await _refreshDio.post(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
        options: Options(headers: const {'Content-Type': 'application/json'}),
      );

      final raw = res.data;
      if (raw is! Map<String, dynamic>) return false;
      final data = raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;

      final newAccess =
          (data['accessToken'] ?? data['access_token'])?.toString();
      final newRefresh =
          (data['refreshToken'] ?? data['refresh_token'])?.toString();

      if (newAccess == null || newAccess.isEmpty) return false;

      await _tokenStorage.saveTokens(
        accessToken: newAccess,
        refreshToken: newRefresh,
      );
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Token refresh failed: $e');
      }
      return false;
    } finally {
      _refreshFuture = null;
    }
  }

  Future<void> _handleExpiredSession() async {
    await _tokenStorage.clearTokens();
    final callback = onSessionExpired;
    if (callback != null) {
      await callback();
    }
  }

  TokenStorage get tokenStorage => _tokenStorage;
}
