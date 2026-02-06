import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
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

  Future<void> _handleLogin() async {
    // Validation : 8 chiffres requis pour le numéro au Togo
    if (_phoneController.text.length != 8 || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez saisir un numéro valide (8 chiffres) et un mot de passe")),
      );
      return;
    }

    setState(() => _isLoading = true);

    // On ajoute le préfixe +228 automatiquement avant l'envoi au service
    final String fullPhone = "+228${_phoneController.text.trim()}";

    try {
      final response = await _authService.login(
        fullPhone,
        _passwordController.text,
      );

      if (response.statusCode == 200) {
        final token = response.data['token'];
        final userData = response.data['user'];
        final int userId = userData['id'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setInt('user_id', userId);
        await prefs.setString('user_name', userData['name'] ?? '');

        debugPrint("✅ Connexion réussie ! Numéro : $fullPhone");

        if (mounted) context.go('/home');
      } else {
        final message = response.data['message'] ?? "Identifiants incorrects";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      debugPrint("Erreur Login: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur de connexion : vérifiez vos accès réseau")),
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
                    "Entrez vos accès pour gérer vos tontines.",
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 45),

                  // INPUT NUMÉRO AVEC PRÉFIXE +228
                  _buildTontiInput(
                    label: "Votre numéro de téléphone",
                    icon: Icons.phone_android_rounded,
                    hint: "90 00 00 00",
                    keyboardType: TextInputType.phone,
                    controller: _phoneController,
                    prefix: "+228 ",
                    maxLength: 8,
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
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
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

  Widget _buildTontiInput({
    required String label,
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    String? prefix,
    int? maxLength,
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
            maxLength: maxLength,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            decoration: InputDecoration(
              counterText: "", // Cache le compteur de caractères
              prefixText: prefix,
              prefixStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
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