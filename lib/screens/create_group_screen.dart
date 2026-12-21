import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/phone.dart';
import '../core/validators.dart';
import '../services/tontine_service.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  // --- VARIABLES D'ÉTAT ---
  int _currentStep = 0;
  bool _isLoading = false;
  int? _createdTontineId;
  final List<String> _memberPhones = [];
  final TextEditingController _memberPhoneController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final TontineService _tontineService = TontineService();

  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _daysController = TextEditingController(text: "30");
  final _lateFeeController = TextEditingController(text: "0");

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _daysController.dispose();
    _lateFeeController.dispose();
    _memberPhoneController.dispose();
    super.dispose();
  }

  // --- LOGIQUE BACKEND ---

  Future<void> _submitTontineBase() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // Les validateurs du formulaire garantissent des nombres valides
    final responseData = await _tontineService.createTontine(
      name: _nameController.text.trim(),
      amount: Validators.parseAmount(_amountController.text)!,
      days: int.parse(_daysController.text.trim()),
      lateFee: Validators.parseAmount(_lateFeeController.text) ?? 0,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    final id = int.tryParse(responseData?['id']?.toString() ?? '');
    if (id == null) {
      _showSnackBar("Impossible de créer le groupe, réessayez.", Colors.red);
      return;
    }
    setState(() {
      _createdTontineId = id;
      _currentStep = 1;
    });
    _showSnackBar("Groupe créé ! Ajoutez les membres.", Colors.green);
  }

  Future<void> _addMemberToBackend() async {
    // Validation du format togolais (8 chiffres)
    if (!TogoPhone.isValidLocal(_memberPhoneController.text)) {
      _showSnackBar("Le numéro doit comporter 8 chiffres", Colors.orange);
      return;
    }

    final fullPhone = TogoPhone.toInternational(_memberPhoneController.text);
    if (_createdTontineId == null) return;
    if (_memberPhones.contains(fullPhone)) {
      _showSnackBar("Ce numéro est déjà dans le groupe", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    final result = await _tontineService.addMember(_createdTontineId!, fullPhone);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.success) {
      setState(() {
        _memberPhones.add(fullPhone);
        _memberPhoneController.clear();
      });
      _showSnackBar("Membre ajouté !", Colors.green);
    } else {
      _showSnackBar(result.message, Colors.red);
    }
  }

  void _showSnackBar(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating));
  }

  // --- INTERFACE (UI) ---

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF6366F1);
    const dark = Color(0xFF0F172A);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: dark,
        title: Text(
          _currentStep == 0 ? "Nouveau Groupe" : "Membres du groupe",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          _buildProgressIndicator(primary),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: primary))
                : (_currentStep == 0 ? _buildForm() : _buildMemberManagement(primary)),
          ),
          _buildBottomAction(primary, dark),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        children: [
          _stepDot(true, color),
          Expanded(child: Container(height: 2, color: _currentStep == 1 ? color : Colors.grey[200])),
          _stepDot(_currentStep == 1, color),
        ],
      ),
    );
  }

  Widget _stepDot(bool active, Color color) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: active ? color : Colors.grey[300],
        shape: BoxShape.circle,
        border: active ? Border.all(color: color.withValues(alpha: 0.2), width: 4) : null,
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Configuration", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _modernInput("Nom de la tontine", _nameController, Icons.edit_note_rounded, validator: Validators.required),
            const SizedBox(height: 20),
            // Modification du label pour préciser "Par tête"
            _modernInput(
              "Cotisation par tête (F CFA)",
              _amountController,
              Icons.payments_outlined,
              isNumber: true,
              validator: Validators.positiveAmount,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _modernInput(
                    "Fréquence (Jours)",
                    _daysController,
                    Icons.calendar_month,
                    isNumber: true,
                    validator: Validators.frequencyDays,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _modernInput(
                    "Amende (F)",
                    _lateFeeController,
                    Icons.gavel_rounded,
                    isNumber: true,
                    validator: Validators.optionalAmount,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberManagement(Color color) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Ajouter des participants", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text("Saisissez les 8 chiffres du numéro Togo", style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _memberPhoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 8, // Limite à 8 chiffres
                  decoration: InputDecoration(
                    counterText: "", // Masquer le compteur
                    prefixText: "+228 ", // Préfixe automatique
                    prefixStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                    hintText: "00000000",
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                onPressed: _addMemberToBackend,
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: color,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            "Liste des membres",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _memberPhones.isEmpty
                ? Center(
                    child: Text("Aucun membre ajouté", style: TextStyle(color: Colors.grey[400])),
                  )
                : ListView.separated(
                    itemCount: _memberPhones.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (c, i) => Container(
                      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person_outline, size: 20),
                        ),
                        title: Text(_memberPhones[i], style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.check_circle, color: Colors.green, size: 20),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _modernInput(
    String label,
    TextEditingController ctrl,
    IconData icon, {
    bool isNumber = false,
    FormFieldValidator<String>? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: const Color(0xFF6366F1)),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildBottomAction(Color primary, Color dark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5)),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: dark,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 60),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        onPressed: _currentStep == 0 ? _submitTontineBase : () => context.go('/groups'),
        child: Text(
          _currentStep == 0 ? "Étape Suivante" : "Finaliser le groupe",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
