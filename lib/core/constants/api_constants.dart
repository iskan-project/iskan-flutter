class ApiConstants {
  static const String baseUrl = 'https://iskan-backend.onrender.com';

  // Health
  static const String healthLive = '/api/health/live';
  static const String healthReady = '/api/health/ready';

  // Auth
  static const String register = '/api/auth/register';
  static const String verifyEmail = '/api/auth/verify-email';
  static const String resendVerification = '/api/auth/resend-verification';
  static const String login = '/api/auth/login';
  static const String me = '/api/auth/me';
  static const String refresh = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';
  static const String googleAuth = '/api/auth/google';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';
}
