import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // 1. Import indispensable pour GoRouter

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Animation infinie pour faire flotter les éléments en arrière-plan
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Palette de couleurs
    const Color primaryColor = Color(0xFF6366F1); // Indigo
    const Color luxuryPurple = Color(0xFFA855F7); // Violet Royal
    const Color accentColor = Color(0xFF0F172A); // Slate

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          // --- ARRIÈRE-PLAN ANIMÉ (Bulles de devises) ---
          _buildCurrencyBubble(Icons.attach_money, 0.1, 0.15, 45, 0, Colors.green),
          _buildCurrencyBubble(Icons.euro, 0.85, 0.1, 35, 2, Colors.blue),
          _buildTextBubble("CFA", 0.15, 0.45, 28, 1, primaryColor),
          _buildCurrencyBubble(Icons.currency_pound, 0.75, 0.4, 30, 4, Colors.amber),
          _buildTextBubble("CFA", 0.8, 0.7, 22, 3, luxuryPurple),
          _buildCurrencyBubble(Icons.attach_money, 0.4, 0.05, 25, 5, Colors.green),
          _buildCurrencyBubble(Icons.currency_bitcoin, 0.05, 0.8, 30, 1.5, Colors.orange),
          _buildTextBubble("CFA", 0.5, 0.85, 20, 2.5, primaryColor),
          _buildCurrencyBubble(Icons.euro, 0.2, 0.9, 25, 4.5, Colors.blue),

          // --- CONTENU PRINCIPAL ---
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // LOGO AVEC EFFET DE LUMIÈRE
                  _buildExtravagantLogo(primaryColor, luxuryPurple),

                  const SizedBox(height: 50),

                  // TITRE "TONTI" AVEC DÉGRADÉ
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFFA855F7), Color(0xFFEC4899)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: const Text(
                      "TONTI",
                      style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -3,
                      ),
                    ),
                  ),

                  const Text(
                    "L'ÉPARGNE INTELLIGENTE",
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF94A3B8),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Gérez vos cotisations avec élégance\net une sécurité absolue.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),

                  const Spacer(flex: 3),

                  // BOUTONS D'ACTION (NAVIGATION CORRIGÉE)
                  _buildActionButtons(context, primaryColor, accentColor),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget pour les icônes flottantes
  Widget _buildCurrencyBubble(IconData icon, double x, double y, double size, double offset, Color color) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double dY = sin((_controller.value * 2 * pi) + offset) * 25;
        return Positioned(
          left: MediaQuery.of(context).size.width * x,
          top: MediaQuery.of(context).size.height * y + dY,
          child: Opacity(
            opacity: 0.15,
            child: Icon(icon, size: size, color: color),
          ),
        );
      },
    );
  }

  // Widget pour le texte "CFA" flottant
  Widget _buildTextBubble(String text, double x, double y, double size, double offset, Color color) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double dY = cos((_controller.value * 2 * pi) + offset) * 25;
        return Positioned(
          left: MediaQuery.of(context).size.width * x,
          top: MediaQuery.of(context).size.height * y + dY,
          child: Opacity(
            opacity: 0.15,
            child: Text(
              text,
              style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, color: color),
            ),
          ),
        );
      },
    );
  }

  // Widget du Logo
  Widget _buildExtravagantLogo(Color p, Color s) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 120,
          width: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: p.withOpacity(0.2),
                blurRadius: 50,
                spreadRadius: 5,
              ),
            ],
          ),
        ),
        Container(
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [p, s]),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: p.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            size: 50,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  // MÉTHODE CORRIGÉE POUR LA NAVIGATION
  Widget _buildActionButtons(BuildContext context, Color primary, Color accent) {
    return Column(
      children: [
        // BOUTON CONNEXION
        GestureDetector(
          // CORRECTION : Utilisation de context.push() pour GoRouter
          onTap: () => context.push('/login'),
          child: Container(
            width: double.infinity,
            height: 65,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [primary, const Color(0xFFA855F7)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                "Démarrer l'expérience",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // BOUTON INSCRIPTION
        TextButton(
          // CORRECTION : Utilisation de context.push() pour GoRouter
          onPressed: () => context.push('/register'),
          style: TextButton.styleFrom(foregroundColor: accent),
          child: const Text(
            "Devenir membre",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1),
          ),
        ),
      ],
    );
  }
}