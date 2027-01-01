import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Result of attempting to retrieve a Google ID token from the platform SDK.
class GoogleSignInTokenResult {
  /// Google ID token for server-side verification (null when user cancelled or configuration failed).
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

/// Web reads google-signin-client_id from index.html by default.
/// Mobile keeps its existing serverClientId configuration.
class GoogleAuthService {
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

  // Creating the web client starts GIS before renderButton is built.
  Stream<GoogleSignInTokenResult> get webTokens {
    if (!kIsWeb) return const Stream.empty();
    return _getClient().onCurrentUserChanged
        .where((account) => account != null)
        .asyncMap((account) => _readToken(account!));
  }

  Future<GoogleSignInTokenResult> _readToken(GoogleSignInAccount account) async {
    final idToken = (await account.authentication).idToken?.trim();
    if (idToken == null || idToken.isEmpty) {
      return const GoogleSignInTokenResult(
        errorMessage: 'تعذر الحصول على رمز التحقق من Google. حاول مجدداً.',
      );
    }
    return GoogleSignInTokenResult(idToken: idToken);
  }

  /// Only native clients use the interactive account picker.
  Future<GoogleSignInTokenResult> signInAndGetIdToken() async {
    if (kIsWeb) {
      return const GoogleSignInTokenResult(
        errorMessage: 'استخدم زر Google لتسجيل الدخول.',
      );
    }
    try {
      final account = await _getClient().signIn();
      if (account == null) {
        return const GoogleSignInTokenResult(cancelled: true);
      }
      return await _readToken(account);
    } catch (e) {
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
