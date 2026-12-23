import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/network/api_error_mapper.dart';
import '../core/network/app_navigator.dart';
import '../core/network/dio_client.dart';
import '../core/storage/token_storage.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final TokenStorage _tokenStorage;

  AuthProvider({
    AuthService? authService,
    TokenStorage? tokenStorage,
    DioClient? dioClient,
  })  : _authService = authService ?? AuthService(dioClient: dioClient),
        _tokenStorage = tokenStorage ?? (dioClient ?? DioClient()).tokenStorage {
    (dioClient ?? DioClient()).onSessionExpired = handleSessionExpired;
  }

  UserModel? _user;
  bool _isLoading = false;
  bool _isRestoring = false;
  String? _errorMessage;
  String? _successMessage;
  Future<void>? _restoreFuture;

  UserModel? get user => _user;
  bool get isLoading => _isLoading || _isRestoring;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isAuthenticated => _user != null;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> handleSessionExpired() async {
    final hadUser = _user != null;
    _user = null;
    _errorMessage = 'انتهت جلستك، يرجى تسجيل الدخول مرة أخرى.';
    notifyListeners();

    if (hadUser) {
      appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/login_screen',
        (route) => false,
      );
    }
  }

  Future<void> restoreSession() {
    if (_restoreFuture != null) return _restoreFuture!;
    _restoreFuture = _performRestoreSession();
    return _restoreFuture!;
  }

  Future<void> _performRestoreSession() async {
    _isRestoring = true;
    notifyListeners();

    try {
      final accessToken = await _tokenStorage.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        _user = null;
        return;
      }

      try {
        _user = await _authService.getMe();
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          final refreshed = await _tryRefreshSession();
          if (!refreshed) {
            await _tokenStorage.clearTokens();
            _user = null;
          }
        }
      }
    } finally {
      _isRestoring = false;
      _restoreFuture = null;
      notifyListeners();
    }
  }

  Future<bool> _tryRefreshSession() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return false;

      final result = await _authService.refreshSession();
      await _persistAuthResult(result);

      if (result.user != null) {
        _user = result.user;
      } else {
        _user = await _authService.getMe();
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(() async {
      final result = await _authService.login(email: email, password: password);
      await _persistAuthResult(result);
      _user = result.user ?? await _authService.getMe();
    });
  }

  Future<bool> loginWithGoogle({
    required String idToken,
    String? role,
  }) async {
    return _runAuthAction(() async {
      final result = await _authService.loginWithGoogle(
        idToken: idToken,
        role: role,
      );
      await _persistAuthResult(result);
      _user = result.user ?? await _authService.getMe();
    });
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String role = 'SEEKER',
  }) async {
    return _runAuthAction(() async {
      final result = await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
        role: role,
      );
      if (result.accessToken != null || result.refreshToken != null) {
        await _persistAuthResult(result);
      }
      if (result.user != null) {
        _user = result.user;
      }
    });
  }

  Future<bool> verifyEmail({
    required String email,
    required String code,
  }) async {
    return _runAuthAction(() async {
      await _authService.verifyEmail(
        email: email.trim(),
        code: code.trim(),
      );
    });
  }

  Future<bool> resendVerification(String email) async {
    return _runAuthAction(() async {
      _successMessage = await _authService.resendVerification(email);
    });
  }

  Future<bool> forgotPassword(String email) async {
    return _runAuthAction(() async {
      _successMessage = await _authService.forgotPassword(email);
    });
  }

  Future<bool> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    return _runAuthAction(() async {
      await _authService.resetPassword(
        email: email,
        token: token,
        newPassword: newPassword,
      );
    });
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await _authService.logout();
    } catch (_) {
      // Clear local session even if server logout call fails.
    } finally {
      _user = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persistAuthResult(AuthResult result) async {
    final access = result.accessToken;
    final refresh = result.refreshToken;
    if (access != null && access.isNotEmpty) {
      await _tokenStorage.saveAccessToken(access);
    }
    if (refresh != null && refresh.isNotEmpty) {
      await _tokenStorage.saveRefreshToken(refresh);
    }
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on DioException catch (e) {
      _errorMessage = ApiErrorMapper.mapDioError(e);
      return false;
    } catch (_) {
      _errorMessage = 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
