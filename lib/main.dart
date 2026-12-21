import 'package:flutter/material.dart';
import 'core/api_client.dart';
import 'core/app_router.dart';

void main() {
  // Session expirée ou révoquée (401) : retour à l'écran de connexion
  onUnauthorized = () => AppRouter.router.go('/login');
  runApp(const TontineApp());
}

class TontineApp extends StatelessWidget {
  const TontineApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF6366F1);
    const Color darkTitleColor = Color(0xFF0F172A);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'TONTI',
      routerConfig: AppRouter.router,

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryColor, primary: primaryColor, secondary: darkTitleColor),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        fontFamily: 'Roboto',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: darkTitleColor,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(color: darkTitleColor, fontSize: 18, fontWeight: FontWeight.bold),
          iconTheme: IconThemeData(color: darkTitleColor),
        ),
      ),
    );
  }
}
