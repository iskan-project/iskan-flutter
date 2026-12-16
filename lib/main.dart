import 'package:flutter/material.dart';
import 'package:ui_app/auth/register_screen.dart';
import 'package:ui_app/screens/app/app_info_screen.dart';
import 'package:ui_app/screens/app/faqs_screen.dart';
import 'package:ui_app/screens/app/home_screen.dart';
import 'package:ui_app/screens/app/main_screen.dart';
import 'package:ui_app/screens/launch_screen.dart';
import 'package:ui_app/screens/out_bording_screen.dart';

import 'auth/login_screen.dart';
import 'package:ui_app/screens/app/categories_screen.dart';
void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/launch_screen',
      routes: {
        '/launch_screen':(context)=>LaunchScreen(),
        '/out_bording_screen':(context)=>OutBordingScreen(),
        '/login_scree':(context)=>LoginScreen(),
        '/register_screen':(context)=>RegisterScreen(),
        '/categories_screen':(context)=>CategoriesScreen(),
        '/home_screen':(context)=>HomeScreen(),
        '/main_screen':(context)=>MainScreen(),
        '/faqs_screen':(context)=>FaqsScreen(),
        '/app_info_screen':(context)=>AppInfoScreen(),
      },
    );
  }
}
