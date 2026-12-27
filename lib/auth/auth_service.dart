import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../core/storage/token_storage.dart';
import '../models/user_model.dart';

class AuthResult {
  final UserModel? user;
  final String? accessToken;
  final String? refreshToken;
  final String? tokenType;
  final int? expiresIn;

  const AuthResult({
    this.user,
    this.accessToken,
    this.refreshToken,
    this.tokenType,
    this.expiresIn,
  });
}

class AuthService {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  AuthService({DioClient? dioClient, TokenStorage? tokenStorage})
      : _dio = (dioClient ?? DioClient()).dio,
        _tokenStorage = tokenStorage ?? (dioClient ?? DioClient()).tokenStorage;

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
    String role = 'SEEKER',
  }) async {
    final res = await _dio.post(
      ApiConstants.register,
      data: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'password': password,
        'role': role,
      },
    );
    return _parseAuthResponse(res.data);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post(
      ApiConstants.login,
      data: {
        'email': email.trim(),
        'password': password,
      },
    );
    return _parseAuthResponse(res.data);
  }

  Future<AuthResult> loginWithGoogle({
    required String idToken,
    String? role,
  }) async {
    final payload = <String, dynamic>{'idToken': idToken};
    if (role != null && role.isNotEmpty) {
      payload['role'] = role;
    }
    final res = await _dio.post(
      ApiConstants.googleAuth,
      data: payload,
    );
    return _parseAuthResponse(res.data);
  }

  Future<AuthResult> refreshSession() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    final res = await _dio.post(
      ApiConstants.refresh,
      data: refreshToken != null ? {'refreshToken': refreshToken} : null,
      options: Options(extra: {'skipAuth': true, 'skipRefresh': true}),
    );
    return _parseAuthResponse(res.data);
  }

  Future<UserModel> getMe() async {
    final res = await _dio.get(ApiConstants.me);
    final body = res.data is Map<String, dynamic>
        ? res.data as Map<String, dynamic>
        : <String, dynamic>{};
    return UserModel.fromJson(body);
  }

  Future<void> verifyEmail({
    required String email,
    required String code,
  }) async {
    await _dio.post(
      ApiConstants.verifyEmail,
      data: {
        'email': email.trim(),
        'token': code.trim(),
      },
    );
  }

  Future<String?> resendVerification(String email) async {
    final res = await _dio.post(
      ApiConstants.resendVerification,
      data: {'email': email.trim()},
    );
    return _extractMessage(res.data);
  }

  Future<String?> forgotPassword(String email) async {
    final res = await _dio.post(
      ApiConstants.forgotPassword,
      data: {'email': email.trim()},
    );
    return _extractMessage(res.data);
  }

  /// Matches Swagger `ResetPasswordDto`: email, token (6 digits), newPassword (8-128).
  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    await _dio.post(
      ApiConstants.resetPassword,
      data: {
        'email': email.trim(),
        'token': token.trim(),
        'newPassword': newPassword,
      },
    );
  }

  Future<void> logout() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _dio.post(
          ApiConstants.logout,
          data: {'refreshToken': refreshToken},
        );
      }
    } finally {
      await _tokenStorage.clearTokens();
    }
  }

  String? _extractMessage(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final msg = raw['message'];
      if (msg is String && msg.trim().isNotEmpty) return msg.trim();
    }
    return null;
  }

  AuthResult _parseAuthResponse(dynamic raw) {
    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final data = (map['data'] is Map<String, dynamic>)
        ? map['data'] as Map<String, dynamic>
        : map;

    final access = (data['accessToken'] ?? data['access_token'])?.toString();
    final refresh = (data['refreshToken'] ?? data['refresh_token'])?.toString();
    final tokenType = (data['tokenType'] ?? data['token_type'])?.toString();

    final rawExpires = data['expiresIn'] ?? data['expires_in'];
    final expiresIn = rawExpires is int
        ? rawExpires
        : int.tryParse(rawExpires?.toString() ?? '');

    UserModel? user;
    if (data['user'] is Map<String, dynamic>) {
      user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } else if (data['email'] != null) {
      user = UserModel.fromJson(data);
    }

    return AuthResult(
      user: user,
      accessToken: access,
      refreshToken: refresh,
      tokenType: tokenType,
      expiresIn: expiresIn,
    );
  }
}
