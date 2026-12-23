import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/auth/login_screen.dart';
import 'package:iskan_project/auth/register_screen.dart';
import 'package:iskan_project/screens/app/app_info_screen.dart';
import 'package:iskan_project/screens/app/categories_screen.dart';
import 'package:iskan_project/screens/app/faqs_screen.dart';
import 'package:iskan_project/screens/app/home_screen.dart';
import 'package:iskan_project/screens/app/main_screen.dart';
import 'package:iskan_project/auth/verify_email_screen.dart';

import 'package:iskan_project/screens/launch_screen.dart';
import 'package:iskan_project/screens/out_bording_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider()..restoreSession(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'إسكان',
      initialRoute: '/launch_screen',
      routes: {
        '/launch_screen': (context) => const LaunchScreen(),
        '/out_bording_screen': (context) => OutBordingScreen(),
        '/login_screen': (context) => const LoginScreen(),
        '/register_screen': (context) => RegisterScreen(),
        '/categories_screen': (context) => CategoriesScreen(),
        '/home_screen': (context) => HomeScreen(),
        '/main_screen': (context) => MainScreen(),
        '/faqs_screen': (context) => FaqsScreen(),
        '/app_info_screen': (context) => AppInfoScreen(),
        '/verify_email_screen': (context) => const VerifyEmailScreen(),

      },
    );
  }
}
