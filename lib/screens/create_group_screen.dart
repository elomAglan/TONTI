import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/tontine_service.dart';

class CreateGroupScreen extends StatefulWidget {
  final dynamic existingGroup;

  const CreateGroupScreen({super.key, this.existingGroup});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  // 1. VARIABLES D'ÉTAT
  int _currentStep = 0;
  bool _isLoading = false;
  int? _createdTontineId;
  final List<String> _memberPhones = [];

  // 2. CONTROLLERS & SERVICES
  final _formKey = GlobalKey<FormState>();
  final TontineService _tontineService = TontineService();

  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late TextEditingController _daysController;
  late TextEditingController _lateFeeController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingGroup?.name ?? "");
    _amountController = TextEditingController(text: widget.existingGroup?.amount?.toString() ?? "");
    _daysController = TextEditingController(text: widget.existingGroup?.frequencyDays?.toString() ?? "30");
    _lateFeeController = TextEditingController(text: widget.existingGroup?.lateFee?.toString() ?? "0");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _daysController.dispose();
    _lateFeeController.dispose();
    super.dispose();
  }

  // 3. MÉTHODES LOGIQUES (BACKEND)

  // Étape 1 : Créer la tontine
  Future<void> _submitTontineBase() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final responseData = await _tontineService.createTontine(
        name: _nameController.text,
        amount: double.parse(_amountController.text),
        days: int.parse(_daysController.text),
        lateFee: double.parse(_lateFeeController.text),
      );

      if (responseData != null) {
        setState(() {
          _createdTontineId = responseData['id'];
          _currentStep = 1; // On passe à l'ajout des membres
        });
        _showSnackBar("Groupe créé ! Ajoutez les participants.", Colors.green);
      } else {
        _showSnackBar("Erreur lors de la création", Colors.red);
      }
    } catch (e) {
      _showSnackBar("Erreur : $e", Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Étape 2 : Ajouter un membre
  Future<void> _addMemberToBackend(String phone) async {
    if (_createdTontineId == null) return;

    setState(() => _isLoading = true);
    final result = await _tontineService.addMember(_createdTontineId!, phone);
    setState(() => _isLoading = false);

    if (result['success']) {
      setState(() => _memberPhones.add(phone));
      _showSnackBar("Membre ajouté !", Colors.green);
    } else {
      _showSnackBar(result['message'], Colors.red);
    }
  }

  void _showSnackBar(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  // 4. INTERFACE (UI)
  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentStep == 0 ? "Paramètres" : "Membres"),
        leading: IconButton(
          icon: Icon(_currentStep == 0 ? Icons.close : Icons.arrow_back),
          onPressed: () {
            if (_currentStep == 0) {
              context.pop();
            } else {
              setState(() => _currentStep = 0);
            }
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (_currentStep == 0 ? _buildForm() : _buildMemberManagement(primaryColor)),
      bottomNavigationBar: _buildBottomBar(primaryColor),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _inputField("Nom du groupe", _nameController, Icons.group),
            const SizedBox(height: 16),
            _inputField("Montant (F CFA)", _amountController, Icons.payments, isNumber: true),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _inputField("Fréquence (Jours)", _daysController, Icons.calendar_today, isNumber: true)),
                const SizedBox(width: 12),
                Expanded(child: _inputField("Amende", _lateFeeController, Icons.gavel, isNumber: true)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberManagement(Color color) {
    return Column(
      children: [
        ListTile(
          title: const Text("Membres du groupe", style: TextStyle(fontWeight: FontWeight.bold)),
          trailing: IconButton(
            icon: Icon(Icons.person_add, color: color),
            onPressed: _openAddMemberDialog,
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _memberPhones.length,
            itemBuilder: (c, i) => ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(_memberPhones[i]),
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            ),
          ),
        ),
      ],
    );
  }

  void _openAddMemberDialog() {
    final phone = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Ajouter par téléphone"),
        content: TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(hintText: "Ex: 90000000"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("Annuler")),
          ElevatedButton(
            onPressed: () {
              if (phone.text.isNotEmpty) {
                _addMemberToBackend(phone.text.trim());
                Navigator.pop(c);
              }
            },
            child: const Text("Ajouter"),
          ),
        ],
      ),
    );
  }

  Widget _inputField(String label, TextEditingController ctrl, IconData icon, {bool isNumber = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (v) => v!.isEmpty ? "Champ requis" : null,
    );
  }

  Widget _buildBottomBar(Color color) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0F172A),
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        // MODIFICATION ICI : On redirige vers /login au lieu de /home
        onPressed: _currentStep == 0 ? _submitTontineBase : () => context.go('/groups'),
        child: Text(_currentStep == 0 ? "Créer le groupe" : "Terminer",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}