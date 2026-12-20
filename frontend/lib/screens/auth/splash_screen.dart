import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Page 2. Opens Onboarding after 2 seconds.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/onboarding');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppText(
                  AuthMock.logo,
                  49,
                  FontWeight.w700,
                  AppColors.surface,
                ),
                const SizedBox(height: 20.7),
                const AppText(
                  AuthMock.tagline,
                  16,
                  FontWeight.w500,
                  AppColors.surface,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
