import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/auth/auth_provider.dart';
import 'package:iskan_project/core/constants/app_colors.dart';
import 'package:iskan_project/core/theme/app_typography.dart';
import 'package:iskan_project/screens/out_bording_screen.dart';
import 'package:iskan_project/widgets/logo_widget.dart';

class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key});

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _navigateNext);
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    if (auth.isLoading) {
      await auth.restoreSession();
      if (!mounted) return;
    }

    if (auth.isAuthenticated) {
      Navigator.of(context).pushReplacementNamed('/main_screen');
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OutBoardingScreen()),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Center(
                child: AppLogo(
                  fontSize: context.fluidFontSize(
                    min: 34,
                    max: 44,
                    webScale: 1.08,
                  ),
                  iconSize: context.fluidFontSize(
                    min: 44,
                    max: 56,
                    webScale: 1.08,
                  ),
                  showArabic: true,
                ),
              ),
              const SizedBox(height: 16),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  'Version 1.0',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary.withValues(alpha: 0.75),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
