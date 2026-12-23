import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/storage/token_storage.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final TokenStorage _tokenStorage;

  AuthProvider({
    AuthService? authService,
    TokenStorage? tokenStorage,
  })  : _authService = authService ?? AuthService(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  UserModel? _user;
  bool _isLoading = false;
  bool _isRestoring = false;
  String? _errorMessage;
  Future<void>? _restoreFuture;

  UserModel? get user => _user;
  bool get isLoading => _isLoading || _isRestoring;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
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
      await _authService.resendVerification(email);
    });
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.logout();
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
    notifyListeners();

    try {
      await action();
      return true;
    } on DioException catch (e) {
      _errorMessage = _mapDioError(e);
      return false;
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _mapDioError(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is List && msg.isNotEmpty) {
        return msg.map((item) => item.toString()).join('\n');
      }
      if (msg is String && msg.trim().isNotEmpty) {
        return msg;
      }
    }

    if (status == 400) return 'بيانات غير صالحة أو حقول ناقصة.';
    if (status == 401) return 'بيانات الدخول غير صحيحة أو انتهت الجلسة.';
    if (status == 409) return 'هذا البريد الإلكتروني مسجل مسبقاً.';
    if (status == 429) return 'محاولات كثيرة جداً، يرجى الانتظار قليلاً.';
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'انتهت مهلة الاتصال بالسيرفر، حاول مرة أخرى.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'تعذر الاتصال بالسيرفر، تحقق من الشبكة.';
    }
    return 'تعذر إتمام الطلب (رمز الحالة: ${status ?? 'غير معروف'}).';
  }
}
