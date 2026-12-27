import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_breakpoints.dart';
import 'package:iskan_project/widgets/logo_widget.dart';
import 'package:iskan_project/widgets/responsive_layout.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();

  bool _didInitArgs = false;
  int _resendCooldown = 0;
  Timer? _cooldownTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitArgs) return;
    _didInitArgs = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && args.trim().isNotEmpty) {
      _emailController.text = args.trim();
    } else if (args is Map<String, dynamic>) {
      final email = args['email']?.toString().trim() ?? '';
      if (email.isNotEmpty) _emailController.text = email;
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  void _startCooldown([int seconds = 60]) {
    _cooldownTimer?.cancel();
    setState(() => _resendCooldown = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        timer.cancel();
        setState(() => _resendCooldown = 0);
      } else {
        setState(() => _resendCooldown -= 1);
      }
    });
  }

  Future<void> _submitVerify() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyEmail(
      email: _emailController.text.trim(),
      code: _tokenController.text.trim(),
    );
    if (!mounted) return;

    if (ok) {
      _showSnack(
        'تم تأكيد البريد الإلكتروني بنجاح. يمكنك تسجيل الدخول الآن.',
        AppColors.primary,
      );
      Navigator.pushReplacementNamed(context, '/login_screen');
      return;
    }

    _showSnack(
      auth.errorMessage ?? 'تعذر تأكيد البريد الإلكتروني.',
      Colors.red,
    );
  }

  Future<void> _resendCode() async {
    final email = _emailController.text.trim();
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      _showSnack('أدخل بريداً إلكترونياً صحيحاً لإعادة الإرسال.', Colors.red);
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.resendVerification(email);
    if (!mounted) return;

    if (ok) {
      _startCooldown(60);
      _showSnack('تم إرسال رمز تحقق جديد إلى بريدك الإلكتروني.', AppColors.primary);
    } else {
      _showSnack(auth.errorMessage ?? 'تعذر إعادة إرسال الرمز.', Colors.red);
    }
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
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
          title: const Text('تأكيد البريد الإلكتروني'),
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
                      const SizedBox(height: 18),
                      Text(
                        'أدخل رمز التحقق',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'تم إرسال رمز تأكيد مكون من 6 أرقام إلى بريدك الإلكتروني.',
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
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (value.isEmpty) return 'أدخل البريد الإلكتروني';
                          final emailRegex =
                              RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                          if (!emailRegex.hasMatch(value)) {
                            return 'صيغة البريد غير صحيحة';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _tokenController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        maxLength: 6,
                        onFieldSubmitted: (_) => _submitVerify(),
                        decoration: const InputDecoration(
                          labelText: 'رمز / توكن التحقق',
                          prefixIcon: Icon(Icons.verified_user_outlined),
                        ),
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (value.isEmpty) return 'أدخل رمز التحقق';
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: auth.isLoading ? null : _submitVerify,
                          child: auth.isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text('تأكيد الحساب'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: (auth.isLoading || _resendCooldown > 0)
                              ? null
                              : _resendCode,
                          child: Text(
                            _resendCooldown > 0
                                ? 'إعادة الإرسال خلال $_resendCooldown ثانية'
                                : 'إعادة إرسال رمز التحقق',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: auth.isLoading
                            ? null
                            : () => Navigator.pushReplacementNamed(
                                  context,
                                  '/login_screen',
                                ),
                        child: const Text(
                          'العودة إلى تسجيل الدخول',
                          style: TextStyle(color: AppColors.primary),
                        ),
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
