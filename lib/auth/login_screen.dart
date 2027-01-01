import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/auth/google_auth_service.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/widgets/google_sign_in_button.dart'
    if (dart.library.js_interop) 'package:iskan_project/widgets/google_sign_in_button_web.dart';
import 'package:iskan_project/widgets/logo_widget.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isPickingGoogle = false;

  late final StreamSubscription<GoogleSignInTokenResult> _googleSubscription;

  @override
  void initState() {
    super.initState();
    _googleSubscription = context.read<AuthProvider>().webGoogleTokens.listen(
      (result) => _submitGoogle(result),
      onError: (Object _) => _submitGoogle(const GoogleSignInTokenResult(
        errorMessage: 'تعذر تسجيل الدخول باستخدام Google. حاول مرة أخرى.',
      )),
    );
  }

  @override
  void dispose() {
    _googleSubscription.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isPickingGoogle || context.read<AuthProvider>().isAnyLoading) return;
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (ok) {
      _showSnackBar('تم تسجيل الدخول بنجاح', AppColors.primary);
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/main_screen',
        (route) => false,
      );
    } else {
      _showSnackBar(
        auth.errorMessage ?? 'فشل تسجيل الدخول',
        Colors.red,
      );
    }
  }

  Future<void> _submitGoogle([GoogleSignInTokenResult? webResult]) async {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final auth = context.read<AuthProvider>();
    if (_isPickingGoogle || auth.isAnyLoading) return;

    setState(() => _isPickingGoogle = true);
    try {
      final tokenResult = webResult ?? await auth.pickGoogleIdToken();
      if (!mounted) return;
      await _completeGoogleLogin(auth, tokenResult);
    } finally {
      if (mounted) setState(() => _isPickingGoogle = false);
    }
  }

  Future<void> _completeGoogleLogin(
    AuthProvider auth,
    GoogleSignInTokenResult tokenResult,
  ) async {
    // Quietly abort if the user closed the Google account picker.
    if (tokenResult.cancelled) return;

    if (!tokenResult.isSuccess) {
      _showSnackBar(
        tokenResult.errorMessage ?? 'تعذر تسجيل الدخول باستخدام Google.',
        Colors.red,
      );
      return;
    }

    final idToken = tokenResult.idToken!;
    final ok = await auth.loginWithGoogle(idToken: idToken);
    if (!mounted) return;

    if (ok) {
      _showSnackBar('تم تسجيل الدخول باستخدام Google بنجاح', AppColors.primary);
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/main_screen',
        (route) => false,
      );
      return;
    }

    // Swagger POST /api/auth/google returns 400 when a brand-new account needs
    // a role (SEEKER / OWNER). Prompt the user cleanly and retry once.
    if (auth.lastErrorStatusCode == 400) {
      final role = await _pickRoleDialog();
      if (role == null || !mounted) return;

      final retryOk = await auth.loginWithGoogle(
        idToken: idToken,
        role: role,
      );
      if (!mounted) return;

      if (retryOk) {
        _showSnackBar(
          'تم إنشاء حسابك وتسجيل الدخول عبر Google بنجاح',
          AppColors.primary,
        );
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/main_screen',
          (route) => false,
        );
        return;
      }
    }

    _showSnackBar(
      auth.errorMessage ?? 'فشل تسجيل الدخول باستخدام Google',
      Colors.red,
    );
  }

  Future<String?> _pickRoleDialog() {
    return showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('اختر نوع الحساب'),
          content: const Text(
            'هذه أول مرة تسجل فيها عبر Google. يرجى تحديد نوع حسابك للمتابعة:',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'OWNER'),
              child: const Text('مالك عقار'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'SEEKER'),
              child: const Text('باحث عن سكن'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            context.isMobile ? AppColors.background : const Color(0xFFF6F8F7),
        appBar: AppBar(
          title: const Text('تسجيل الدخول'),
          backgroundColor:
              context.isMobile ? AppColors.background : Colors.transparent,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: ResponsiveCardShell(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: AppLogo(showArabic: true)),
                      const SizedBox(height: 20),
                      Text(
                        'مرحباً بعودتك',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'أدخل بريدك الإلكتروني وكلمة المرور للمتابعة',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        maxLength: 191,
                        decoration: const InputDecoration(
                          labelText: 'البريد الإلكتروني',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (v.isEmpty) return 'أدخل البريد الإلكتروني';
                          final emailRegex =
                              RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                          if (!emailRegex.hasMatch(v)) {
                            return 'صيغة البريد الإلكتروني غير صحيحة';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        maxLength: 128,
                        decoration: InputDecoration(
                          labelText: 'كلمة المرور',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'أدخل كلمة المرور';
                          }
                          return null;
                        },
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: (auth.isAnyLoading || _isPickingGoogle)
                              ? null
                              : () => Navigator.pushNamed(
                                    context,
                                    '/forgot_password_screen',
                                  ),
                          child: const Text(
                            'نسيت كلمة المرور؟',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: (auth.isAnyLoading || _isPickingGoogle)
                              ? null
                              : _submit,
                          child: auth.isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text('تسجيل الدخول'),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'أو',
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 18),
                      GoogleSignInButton(
                        isLoading: _isPickingGoogle || auth.isGoogleLoading,
                        onPressed: (auth.isAnyLoading || _isPickingGoogle)
                            ? null
                            : _submitGoogle,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'ليس لديك حساب؟',
                            style: textTheme.bodyMedium,
                          ),
                          TextButton(
                            onPressed: (auth.isAnyLoading || _isPickingGoogle)
                                ? null
                                : () => Navigator.pushNamed(
                                      context,
                                      '/register_screen',
                                    ),
                            child: const Text(
                              'إنشاء حساب جديد',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
