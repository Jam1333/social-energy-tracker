import 'package:flutter/material.dart';
import 'router.dart';
import 'theme.dart';

class SocialEnergyApp extends StatelessWidget {
  const SocialEnergyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = AppRouter.router;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Social Energy Tracker',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}
