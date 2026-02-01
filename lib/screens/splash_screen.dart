import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Import indispensable

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // LANCER LA REDIRECTION APRÈS UN DÉLAI
    _navigateToNext();
  }

  void _navigateToNext() async {
    // On attend 3 secondes pour laisser le temps de voir le logo
    await Future.delayed(const Duration(seconds: 3));

    // On vérifie si l'écran est toujours affiché avant de naviguer
    if (mounted) {
      // CORRECTION : On utilise context.go('/') pour aller vers WelcomeScreen
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF6366F1), // Ta couleur indigo
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ton logo ou icône
            Icon(Icons.account_balance_wallet_rounded, size: 80, color: Colors.white),
            SizedBox(height: 20),
            Text(
              "TONTI",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            SizedBox(height: 20),
            // Petit indicateur de chargement
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}