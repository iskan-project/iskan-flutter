import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/auth/forgot_password_screen.dart';
import 'package:iskan_project/auth/login_screen.dart';
import 'package:iskan_project/auth/register_screen.dart';
import 'package:iskan_project/auth/reset_password_screen.dart';
import 'package:iskan_project/auth/verify_email_screen.dart';
import 'package:iskan_project/core/network/app_navigator.dart';
import 'package:iskan_project/core/theme/app_theme.dart';
import 'package:iskan_project/core/theme/app_typography.dart';
import 'package:iskan_project/providers/admin_listings_provider.dart';
import 'package:iskan_project/providers/favorites_provider.dart';
import 'package:iskan_project/providers/inquiries_provider.dart';
import 'package:iskan_project/providers/listings_provider.dart';
import 'package:iskan_project/providers/locations_provider.dart';
import 'package:iskan_project/providers/owner_listings_provider.dart';
import 'package:iskan_project/screens/app/app_info_screen.dart';
import 'package:iskan_project/screens/app/categories_screen.dart';
import 'package:iskan_project/screens/app/faqs_screen.dart';
import 'package:iskan_project/screens/app/home_screen.dart';
import 'package:iskan_project/screens/app/main_screen.dart';
import 'package:iskan_project/screens/launch_screen.dart';
import 'package:iskan_project/screens/out_bording_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..restoreSession(),
        ),
        ChangeNotifierProvider(create: (_) => LocationsProvider()),
        ChangeNotifierProvider(create: (_) => ListingsProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => OwnerListingsProvider()),
        ChangeNotifierProvider(create: (_) => InquiriesProvider()),
        ChangeNotifierProvider(create: (_) => AdminListingsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'إسكان',
      theme: AppTheme.build(width),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: AppTypography.safeTextScaler(context),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      initialRoute: '/launch_screen',
      routes: {
        '/launch_screen': (context) => const LaunchScreen(),
        '/out_bording_screen': (context) => const OutBoardingScreen(),
        '/login_screen': (context) => const LoginScreen(),
        '/register_screen': (context) => const RegisterScreen(),
        '/verify_email_screen': (context) => const VerifyEmailScreen(),
        '/forgot_password_screen': (context) => const ForgotPasswordScreen(),
        '/reset_password_screen': (context) => const ResetPasswordScreen(),
        '/categories_screen': (context) => const CategoriesScreen(),
        '/home_screen': (context) => const HomeScreen(),
        '/main_screen': (context) => const MainScreen(),
        '/faqs_screen': (context) => const FaqsScreen(),
        '/app_info_screen': (context) => const AppInfoScreen(),
      },
    );
  }
}
