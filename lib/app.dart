import 'package:flutter/material.dart';
import 'core/constants/app_theme.dart';
import 'core/constants/app_router.dart';

class CircularXApp extends StatelessWidget {
  const CircularXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CircularX Broker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: AppRouter.router,
    );
  }
}
