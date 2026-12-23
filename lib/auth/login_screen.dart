import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _gmailText;
  late TextEditingController _passText;
  late TapGestureRecognizer _tabGestureRecognizer;
  String? _gmailError;
  String? _passError;

  @override
  void initState() {
    super.initState();
    _gmailText = TextEditingController();
    _passText = TextEditingController();
    _tabGestureRecognizer = TapGestureRecognizer()
      ..onTap = navigateToRegisterScreen;
  }

  void navigateToRegisterScreen() {
    Navigator.pushNamed(context, '/register_screen');
  }

  @override
  void dispose() {
    _passText.dispose();
    _gmailText.dispose();
    _tabGestureRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'LOGIN',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Welcome Back - ', style: TextStyle(fontSize: 26)),
              const Text(
                'Enter your email and password',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 11),
              // ========== EMAIL FIELD ==========
              TextField(
                controller: _gmailText,
                keyboardType: TextInputType.emailAddress,
                maxLength: 100,
                minLines: 1,
                maxLines: 3,
                onChanged: (String value) {
                  if (value.isNotEmpty && _gmailError != null) {
                    setState(() {
                      _gmailError = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  errorText: _gmailError,
                  hintText: 'Email',
                  prefixIcon: const Icon(Icons.email),
                  suffix: const Icon(Icons.check, color: Colors.blue, size: 28),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 1,
                      style: BorderStyle.solid,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Colors.blue,
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 11),
              // ========== PASSWORD FIELD ==========
              TextField(
                controller: _passText,
                obscureText: true,
                obscuringCharacter: '*',
                onChanged: (String value) {
                  if (value.isNotEmpty && _passError != null) {
                    setState(() {
                      _passError = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  errorText: _passError,
                  hintText: 'PassWord',
                  prefixIcon: const Icon(Icons.lock),
                  suffix: const Icon(Icons.check, color: Colors.blue, size: 28),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 1,
                      style: BorderStyle.solid,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Colors.blue,
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: auth.isLoading ? null : performLogin,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                child: auth.isLoading
                    ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                    : const Text(
                  'Login',
                  style: TextStyle(color: Colors.white, fontSize: 26),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: RichText(
                  text: TextSpan(
                    text: "Don't have an account",
                    style: const TextStyle(color: Colors.black26),
                    children: <InlineSpan>[
                      const TextSpan(text: '  '),
                      TextSpan(
                        recognizer: _tabGestureRecognizer,
                        text: 'Start new',
                        style: const TextStyle(color: Colors.blue),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool checkData() {
    final email = _gmailText.text.trim();
    final password = _passText.text;

    setState(() {
      _gmailError = email.isEmpty
          ? 'Enter your Gmail'
          : (!email.contains('@') ? 'Invalid email format' : null);
      _passError = password.isEmpty ? 'Enter your password' : null;
    });

    return _gmailError == null && _passError == null;
  }

  Future<void> performLogin() async {
    if (!checkData()) return;
    await login();
  }

  Future<void> login() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(
      email: _gmailText.text.trim(),
      password: _passText.text,
    );

    if (!mounted) return;

    if (ok) {
      showSnackBar('تم تسجيل الدخول بنجاح', Colors.green);
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/main_screen');
    } else {
      showSnackBar(
        auth.errorMessage ?? 'فشل تسجيل الدخول',
        Colors.red,
      );
    }
  }

  void showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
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
}
