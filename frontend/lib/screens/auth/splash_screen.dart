import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../services/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Page 2. After 2 seconds opens Onboarding, or the home screen when a
/// login is saved on the device.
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
      if (!mounted) return;
      final user = Session.user.value;
      Navigator.pushReplacementNamed(
        context,
        user == null ? '/onboarding' : Session.homeRoute(user),
      );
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
