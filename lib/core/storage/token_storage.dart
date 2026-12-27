import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure token storage with an in-memory fallback for Web environments where
/// browser privacy policies or non-HTTPS origins restrict Web Crypto storage.
class TokenStorage {
  static const _accessKey = 'iskan_access_token';
  static const _refreshKey = 'iskan_refresh_token';

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = {};

  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await saveAccessToken(accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await saveRefreshToken(refreshToken);
    }
  }

  Future<void> saveAccessToken(String accessToken) =>
      _write(_accessKey, accessToken);

  Future<void> saveRefreshToken(String refreshToken) =>
      _write(_refreshKey, refreshToken);

  Future<String?> getAccessToken() => _read(_accessKey);

  Future<String?> getRefreshToken() => _read(_refreshKey);

  Future<void> clearTokens() async {
    _memoryFallback.remove(_accessKey);
    _memoryFallback.remove(_refreshKey);
    try {
      await _storage.delete(key: _accessKey);
      await _storage.delete(key: _refreshKey);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('TokenStorage clear warning: $e');
      }
    }
  }

  Future<void> _write(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('TokenStorage write fallback ($key): $e');
      }
    }
  }

  Future<String?> _read(String key) async {
    try {
      final stored = await _storage.read(key: key);
      if (stored != null && stored.isNotEmpty) {
        _memoryFallback[key] = stored;
        return stored;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('TokenStorage read fallback ($key): $e');
      }
    }
    return _memoryFallback[key];
  }
}
