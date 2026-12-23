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
        _tokenStorage = tokenStorage ?? TokenStorage();

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
    String role = 'SEEKER',
  }) async {
    final res = await _dio.post(
      ApiConstants.register,
      data: {
        'fullName': fullName,
        'email': email,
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
      data: {'email': email, 'password': password},
    );
    return _parseAuthResponse(res.data);
  }

  Future<AuthResult> loginWithGoogle({
    required String idToken,
    String role = 'SEEKER',
  }) async {
    final res = await _dio.post(
      ApiConstants.googleAuth,
      data: {'idToken': idToken, 'role': role},
    );
    return _parseAuthResponse(res.data);
  }

  Future<AuthResult> refreshSession() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    final res = await _dio.post(
      ApiConstants.refresh,
      data: refreshToken != null ? {'refreshToken': refreshToken} : null,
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



  Future<void> resendVerification(String email) async {
    await _dio.post(ApiConstants.resendVerification, data: {'email': email});
    print('VERIFY PAYLOAD: $email'); // اطبع الجسم المرسل قبل الطلب

  }

  Future<void> forgotPassword(String email) async {
    await _dio.post(ApiConstants.forgotPassword, data: {'email': email});
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _dio.post(
      ApiConstants.resetPassword,
      data: {'token': token, 'newPassword': newPassword},
    );
  }

  Future<void> logout() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    try {
      await _dio.post(
        ApiConstants.logout,
        data: refreshToken != null ? {'refreshToken': refreshToken} : null,
      );
    } finally {
      await _tokenStorage.clearTokens();
    }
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
