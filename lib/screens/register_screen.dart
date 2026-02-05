import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart'; // Import pour gérer les réponses
import '../services/auth_service.dart'; // Importe ton service ici

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // 1. DÉCLARATION DES CONTROLLERS
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final AuthService _authService = AuthService();
  bool _isLoading = false;

  // Libérer la mémoire
  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 2. FONCTION DE SOUMISSION
  Future<void> _handleRegister() async {
    // Validation basique
    if (_nameController.text.isEmpty || _phoneController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _authService.register(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
      );

      if (response.statusCode == 200) {
        // Succès : Laravel a retourné le token et l'utilisateur
        context.go('/login');
      } else {
        // Erreur de validation (ex: 422 téléphone déjà utilisé)
        String errorMsg = response.data['message'] ?? "Erreur lors de l'inscription";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible de contacter le serveur")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF6366F1);
    const Color luxuryPurple = Color(0xFFA855F7);
    const Color accentColor = Color(0xFF0F172A);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          Positioned(top: 100, right: -30, child: _buildTextBubble("CFA", 80, primaryColor.withOpacity(0.04))),
          Positioned(bottom: 50, left: -20, child: Icon(Icons.euro, size: 100, color: luxuryPurple.withOpacity(0.04))),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  // BARRE DE NAVIGATION (Inchangée)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_ios_new_rounded)),
                      // ... ton icône wallet
                    ],
                  ),

                  const SizedBox(height: 35),
                  // TITRE (Inchangé)
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(colors: [primaryColor, luxuryPurple]).createShader(bounds),
                    child: const Text("Rejoindre\nTONTI", style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1)),
                  ),

                  const SizedBox(height: 40),

                  // 3. UTILISATION DES CONTROLLERS DANS LES INPUTS
                  _buildTontiInput(
                    label: "Nom complet",
                    icon: Icons.person_outline_rounded,
                    hint: "Ex: Jean Dupont",
                    controller: _nameController, // AJOUTÉ
                  ),
                  const SizedBox(height: 20),
                  _buildTontiInput(
                    label: "Numéro de téléphone",
                    icon: Icons.phone_android_rounded,
                    hint: "+228 98 80 16 67",
                    keyboardType: TextInputType.phone,
                    controller: _phoneController, // AJOUTÉ
                  ),
                  const SizedBox(height: 20),
                  _buildTontiInput(
                    label: "Mot de passe",
                    icon: Icons.lock_outline_rounded,
                    hint: "••••••••",
                    isPassword: true,
                    controller: _passwordController, // AJOUTÉ
                  ),

                  const SizedBox(height: 40),

                  // 4. BOUTON D'ACTION AVEC ÉTAT DE CHARGEMENT
                  GestureDetector(
                    onTap: _isLoading ? null : _handleRegister,
                    child: Container(
                      width: double.infinity,
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [primaryColor, luxuryPurple]),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Center(
                        child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("S'inscrire maintenant", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),
                  // LIEN VERS CONNEXION (Inchangé)
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // AJOUT DU PARAMÈTRE CONTROLLER DANS LE WIDGET RÉUTILISABLE
  Widget _buildTontiInput({
    required String label,
    required IconData icon,
    required String hint,
    required TextEditingController controller, // AJOUTÉ
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontSize: 14)),
        ),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: TextField(
            controller: controller, // LIEN AVEC LE CONTROLLER
            obscureText: isPassword,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFF6366F1), size: 20),
              hintText: hint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextBubble(String text, double size, Color color) {
    return Text(text, style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, color: color));
  }
}