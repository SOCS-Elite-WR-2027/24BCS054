import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../screens/onboarding_screen.dart';
import '../state/catchat_controller.dart';
import 'app_shell.dart';

class CatChatApp extends StatelessWidget {
  const CatChatApp({
    super.key,
    required this.controller,
  });

  final CatChatController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: controller.themeMode,
          home: controller.isOnboardingComplete
              ? AppShell(controller: controller)
              : OnboardingScreen(controller: controller),
        );
      },
    );
  }
}
