import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Import indispensable

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF6366F1); // Indigo
    const Color luxuryPurple = Color(0xFFA855F7); // Violet doux
    const Color accentColor = Color(0xFF0F172A); // Ardoise foncé

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          Positioned(
            top: 100,
            right: -30,
            child: _buildTextBubble("CFA", 80, primaryColor.withOpacity(0.04)),
          ),
          Positioned(
            bottom: 50,
            left: -20,
            child: Icon(Icons.euro, size: 100, color: luxuryPurple.withOpacity(0.04)),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),

                  // BARRE DE NAVIGATION
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        // REMPLACEMENT : Navigator.pop -> context.pop()
                        onTap: () => context.pop(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                            ],
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: accentColor),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryColor.withOpacity(0.1), luxuryPurple.withOpacity(0.1)]
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.account_balance_wallet_rounded, color: primaryColor, size: 24),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [primaryColor, luxuryPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: const Text(
                      "Rejoindre\nTONTI",
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -1.5,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Créez votre compte en quelques secondes.",
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 16, fontWeight: FontWeight.w500),
                  ),

                  const SizedBox(height: 40),

                  _buildTontiInput(
                    label: "Nom complet",
                    icon: Icons.person_outline_rounded,
                    hint: "Ex: Jean Dupont",
                  ),
                  const SizedBox(height: 20),
                  _buildTontiInput(
                    label: "Numéro de téléphone",
                    icon: Icons.phone_android_rounded,
                    hint: "+228 98 80 16 67",
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),
                  _buildTontiInput(
                    label: "Mot de passe",
                    icon: Icons.lock_outline_rounded,
                    hint: "••••••••",
                    isPassword: true,
                  ),

                  const SizedBox(height: 40),

                  // BOUTON D'ACTION
                  GestureDetector(
                    // REMPLACEMENT : Navigator.pushNamed -> context.go()
                    // On utilise .go('/home') car une fois inscrit, on ne veut pas
                    // que l'utilisateur puisse revenir en arrière sur le formulaire.
                    onTap: () => context.go('/home'),
                    child: Container(
                      width: double.infinity,
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [primaryColor, luxuryPurple],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withOpacity(0.25),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          "S'inscrire maintenant",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // LIEN VERS CONNEXION
                  Center(
                    child: TextButton(
                      // REMPLACEMENT : Navigator.pushNamed -> context.push()
                      onPressed: () => context.push('/login'),
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 15),
                          children: [
                            TextSpan(text: "Déjà membre ? "),
                            TextSpan(
                              text: "Se connecter",
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTontiInput({
    required String label,
    required IconData icon,
    required String hint,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
              fontSize: 14,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            obscureText: isPassword,
            keyboardType: keyboardType,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFF6366F1), size: 20),
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 15),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextBubble(String text, double size, Color color) {
    return Text(
      text,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, color: color),
    );
  }
}