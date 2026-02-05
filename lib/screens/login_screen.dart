import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart'; // Import de ton service
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 1. Déclaration des contrôleurs et du service
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 2. Logique de connexion
Future<void> _handleLogin() async {
    if (_phoneController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _authService.login(
        _phoneController.text.trim(),
        _passwordController.text,
      );

      if (response.statusCode == 200) {
        // 1. Extraire le token ET les infos utilisateur
        final token = response.data['token'];
        final userData = response.data['user'];
        final int userId = userData['id'];

        // 2. Sauvegarder dans les SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setInt('user_id', userId);
        await prefs.setString('user_name', userData['name'] ?? '');

        // 3. LOG DE DEBUG
        debugPrint("✅ Connexion réussie ! ID Utilisateur : $userId");

        // 4. Navigation
        if (mounted) context.go('/home');
      } else {
        // Cas où le code n'est pas 200 (ex: 401)
        final message = response.data['message'] ?? "Erreur de connexion";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      debugPrint("Erreur Login: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Serveur injoignable ou erreur réseau")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
          Positioned(
            top: -50,
            right: -30,
            child: CircleAvatar(
              radius: 80,
              backgroundColor: primaryColor.withOpacity(0.04),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  // Barre de retour
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: accentColor),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(colors: [primaryColor, luxuryPurple]).createShader(bounds),
                    child: const Text(
                      "Bon retour !",
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Heureux de vous revoir sur TONTI.",
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 16, fontWeight: FontWeight.w500),
                  ),

                  const SizedBox(height: 45),

                  // 3. Liaison avec les controllers
                  _buildTontiInput(
                    label: "Numéro de téléphone",
                    icon: Icons.phone_android_rounded,
                    hint: "+228 98 80 16 67",
                    keyboardType: TextInputType.phone,
                    controller: _phoneController,
                  ),
                  const SizedBox(height: 25),
                  _buildTontiInput(
                    label: "Mot de passe",
                    icon: Icons.lock_person_rounded,
                    hint: "••••••••",
                    isPassword: true,
                    controller: _passwordController,
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: Text("Oublié ?", style: TextStyle(color: primaryColor.withOpacity(0.8), fontWeight: FontWeight.w700)),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // BOUTON DE CONNEXION
                  GestureDetector(
                    onTap: _isLoading ? null : _handleLogin,
                    child: Container(
                      width: double.infinity,
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [primaryColor, luxuryPurple]),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(color: primaryColor.withOpacity(0.25), blurRadius: 15, offset: const Offset(0, 8)),
                        ],
                      ),
                      child: Center(
                        child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Se connecter", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 35),

                  Center(
                    child: TextButton(
                      onPressed: () => context.push('/register'),
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 15),
                          children: [
                            TextSpan(text: "Pas encore membre ? "),
                            TextSpan(text: "S'inscrire", style: TextStyle(color: primaryColor, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Input avec Controller ajouté
  Widget _buildTontiInput({
    required String label,
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontSize: 14)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          ),
          child: TextField(
            controller: controller,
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
}