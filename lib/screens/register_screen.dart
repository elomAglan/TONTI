import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/phone.dart';
import '../services/auth_service.dart';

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

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 2. FONCTION DE SOUMISSION CORRIGÉE
  Future<void> _handleRegister() async {
    // Validation spécifique au Togo (8 chiffres)
    if (_nameController.text.trim().isEmpty ||
        !TogoPhone.isValidLocal(_phoneController.text) ||
        _passwordController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Saisissez un nom, un numéro valide (8 chiffres) et un mot de passe d'au moins 8 caractères"),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await _authService.register(
      name: _nameController.text.trim(),
      phone: TogoPhone.toInternational(_phoneController.text),
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(result.message), backgroundColor: result.success ? Colors.green : null));
    if (result.success) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF6366F1);
    const Color luxuryPurple = Color(0xFFA855F7);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          Positioned(top: 100, right: -30, child: _buildTextBubble("CFA", 80, primaryColor.withValues(alpha: 0.04))),
          Positioned(
            bottom: 50,
            left: -20,
            child: Icon(Icons.euro, size: 100, color: luxuryPurple.withValues(alpha: 0.04)),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  ),

                  const SizedBox(height: 35),
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        const LinearGradient(colors: [primaryColor, luxuryPurple]).createShader(bounds),
                    child: const Text(
                      "Rejoindre\nTONTI",
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1),
                    ),
                  ),

                  const SizedBox(height: 40),

                  _buildTontiInput(
                    label: "Nom complet",
                    icon: Icons.person_outline_rounded,
                    hint: "Ex: Koffi Mensah",
                    controller: _nameController,
                  ),
                  const SizedBox(height: 20),

                  // INPUT NUMÉRO AVEC PRÉFIXE +228 AUTOMATIQUE
                  _buildTontiInput(
                    label: "Numéro de téléphone",
                    icon: Icons.phone_android_rounded,
                    hint: "90 00 00 00",
                    keyboardType: TextInputType.phone,
                    controller: _phoneController,
                    prefix: "+228 ", // Ajouté
                    maxLength: 8, // Ajouté
                  ),

                  const SizedBox(height: 20),
                  _buildTontiInput(
                    label: "Mot de passe",
                    icon: Icons.lock_outline_rounded,
                    hint: "••••••••",
                    isPassword: true,
                    controller: _passwordController,
                  ),

                  const SizedBox(height: 40),

                  GestureDetector(
                    onTap: _isLoading ? null : _handleRegister,
                    child: Container(
                      width: double.infinity,
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [primaryColor, luxuryPurple]),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: _isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text(
                                "S'inscrire maintenant",
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),
                  Center(
                    child: TextButton(
                      onPressed: () => context.go('/login'),
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 15),
                          children: [
                            TextSpan(text: "Déjà membre ? "),
                            TextSpan(
                              text: "Se connecter",
                              style: TextStyle(color: primaryColor, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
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
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontSize: 14),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword,
            keyboardType: keyboardType,
            maxLength: maxLength,
            style: const TextStyle(fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              counterText: "", // Masque le compteur 0/8
              prefixText: prefix,
              prefixStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 16),
              prefixIcon: Icon(icon, color: const Color(0xFF6366F1), size: 20),
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[300]),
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
