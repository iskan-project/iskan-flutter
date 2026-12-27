import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Result of attempting to retrieve a Google ID token from the platform SDK.
class GoogleSignInTokenResult {
  /// Verified Google ID token (null when user cancelled or configuration failed).
  final String? idToken;

  /// True when the user dismissed or cancelled the Google sign-in prompt.
  final bool cancelled;

  /// User-facing Arabic error message when sign-in failed unexpectedly.
  final String? errorMessage;

  const GoogleSignInTokenResult({
    this.idToken,
    this.cancelled = false,
    this.errorMessage,
  });

  bool get isSuccess => idToken != null && idToken!.isNotEmpty;
}

/// Cross-platform Google Sign-In helper for Flutter Web (Chrome) & Mobile.
///
/// Configuration required before testing against the live backend:
/// 1. Replace `YOUR_GOOGLE_WEB_CLIENT_ID.apps.googleusercontent.com` in
///    `web/index.html` (or pass `--dart-define=GOOGLE_WEB_CLIENT_ID=...`).
/// 2. On Android, add your app SHA-1 / SHA-256 fingerprint in Google Cloud
///    Console / Firebase and configure the SAME Web Client ID as
///    `serverClientId` so Google issues an `idToken` matching ISKAN Backend.
class GoogleAuthService {
  /// Configure via `--dart-define=GOOGLE_WEB_CLIENT_ID=...` or replace the
  /// placeholder string below with your Google Cloud OAuth 2.0 Web Client ID.
  static const String webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  GoogleSignIn? _client;

  GoogleSignIn _getClient() {
    if (_client != null) return _client!;

    final configuredClientId = webClientId.trim();
    if (kIsWeb) {
      // On Web, google_sign_in reads the Client ID from either `clientId` here
      // or `<meta name="google-signin-client_id" ...>` in `web/index.html`.
      _client = GoogleSignIn(
        clientId: configuredClientId.isNotEmpty ? configuredClientId : null,
        scopes: const ['email', 'profile'],
      );
    } else {
      // On Android/iOS, `serverClientId` must be the Web OAuth Client ID so
      // `authentication.idToken` is minted for the NestJS backend audience.
      _client = GoogleSignIn(
        serverClientId:
            configuredClientId.isNotEmpty ? configuredClientId : null,
        scopes: const ['email', 'profile'],
      );
    }
    return _client!;
  }

  /// Launches the Google account picker and returns a Google `idToken`.
  /// Returns `cancelled: true` if the user closes the popup/dialog.
  Future<GoogleSignInTokenResult> signInAndGetIdToken() async {
    try {
      final googleSignIn = _getClient();
      final googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        return const GoogleSignInTokenResult(cancelled: true);
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken?.trim();

      if (idToken == null || idToken.isEmpty) {
        if (kDebugMode) {
          debugPrint(
            '[GoogleAuthService] Missing idToken. '
            'On Web, verify WEB_CLIENT_ID in web/index.html and GIS config. '
            'On Android, verify serverClientId and SHA-1 fingerprint.',
          );
        }
        return const GoogleSignInTokenResult(
          errorMessage:
              'تعذر الحصول على رمز التحقق من Google. تأكد من إعداد Google Client ID ثم حاول مجدداً.',
        );
      }

      return GoogleSignInTokenResult(idToken: idToken);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[GoogleAuthService] signIn error: $e');
      }
      final msg = e.toString().toLowerCase();
      if (msg.contains('cancel') || msg.contains('popup_closed')) {
        return const GoogleSignInTokenResult(cancelled: true);
      }
      if (msg.contains('client_id') ||
          msg.contains('clientid') ||
          msg.contains('idpiframe_initialization_failed')) {
        return const GoogleSignInTokenResult(
          errorMessage:
              'خدمة تسجيل الدخول عبر Google غير مهيأة بعد (Google Client ID مفقود).',
        );
      }
      return const GoogleSignInTokenResult(
        errorMessage: 'تعذر إتمام تسجيل الدخول باستخدام Google. حاول مرة أخرى.',
      );
    }
  }

  /// Optional helper to clear the cached Google account selection.
  Future<void> signOut() async {
    try {
      await _client?.signOut();
    } catch (_) {
      // Ignore SDK sign-out errors silently.
    }
  }
}
