import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/group.dart';
import '../models/member.dart';

class CreateGroupScreen extends StatefulWidget {
  final Group? existingGroup; // Permet de recevoir un groupe à modifier

  const CreateGroupScreen({super.key, this.existingGroup});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late TextEditingController _daysController;
  late List<Member> _members;

  @override
  void initState() {
    super.initState();
    // On initialise avec les données existantes si elles sont présentes
    _nameController = TextEditingController(text: widget.existingGroup?.name ?? "");
    _amountController = TextEditingController(text: widget.existingGroup?.totalAmount.toString() ?? "");
    _daysController = TextEditingController(text: widget.existingGroup?.cycleDays?.toString() ?? "30");
    _members = widget.existingGroup != null ? List.from(widget.existingGroup!.members) : [];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  void _saveGroup() {
    if (_members.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ajoutez au moins 2 participants")));
      return;
    }

    final newGroup = Group(
      name: _nameController.text,
      totalAmount: double.tryParse(_amountController.text) ?? 0,
      members: _members,
      cycleDays: int.tryParse(_daysController.text) ?? 30,
      isFinished: false, // On reset le statut pour le nouveau cycle
    );

    context.pop(newGroup);
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        title: Text(widget.existingGroup != null ? "Redémarrer Cycle" : "Paramètres"),
        leading: IconButton(
          icon: Icon(_currentStep == 0 ? Icons.close : Icons.chevron_left, size: 30),
          onPressed: () {
            if (_currentStep == 0) {
              context.pop();
            } else {
              setState(() => _currentStep = 0);
            }
          },
        ),
      ),
      body: Column(
        children: [
          _buildStepIndicator(primaryColor),
          Expanded(
            child: _currentStep == 0 ? _stepFinance(primaryColor) : _stepMembers(primaryColor),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(primaryColor),
    );
  }

  Widget _buildStepIndicator(Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Container(height: 4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 4, decoration: BoxDecoration(color: _currentStep == 1 ? color : Colors.grey[200], borderRadius: BorderRadius.circular(2)))),
        ],
      ),
    );
  }

  Widget _stepFinance(Color color) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Détails financiers", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            _inputLabel("Nom de la tontine"),
            TextFormField(
              controller: _nameController,
              decoration: _inputStyle("Ex: Commerce", Icons.label_important_outline),
              validator: (v) => v!.isEmpty ? "Requis" : null,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _inputLabel("Montant"),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: _inputStyle("F CFA", Icons.payments_outlined),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _inputLabel("Cycle (J)"),
                      TextFormField(
                        controller: _daysController,
                        keyboardType: TextInputType.number,
                        decoration: _inputStyle("30", Icons.event_repeat),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepMembers(Color color) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Participants", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.shuffle, color: Colors.orange), onPressed: () => setState(() => _members.shuffle())),
                ],
              ),
              const SizedBox(height: 16),
              _addActionButton(color),
            ],
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _members.length,
            onReorder: (oldIdx, newIdx) {
              setState(() {
                if (newIdx > oldIdx) newIdx -= 1;
                _members.insert(newIdx, _members.removeAt(oldIdx));
              });
            },
            itemBuilder: (context, index) => _memberTile(_members[index], index),
          ),
        ),
      ],
    );
  }

  Widget _memberTile(Member m, int index) {
    return ListTile(
      key: ValueKey(m.id),
      leading: CircleAvatar(child: Text("${index + 1}")),
      title: Text(m.name),
      trailing: IconButton(
        icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
        onPressed: () => setState(() => _members.removeAt(index)),
      ),
    );
  }

  Widget _buildBottomBar(Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0F172A),
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: () {
          if (_currentStep == 0) {
            if (_formKey.currentState!.validate()) setState(() => _currentStep = 1);
          } else {
            _saveGroup();
          }
        },
        child: Text(_currentStep == 0 ? "Continuer" : "Valider le Cycle", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  InputDecoration _inputStyle(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF6366F1)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    );
  }

  Widget _inputLabel(String label) => Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF475569)));

  Widget _addActionButton(Color color) {
    return InkWell(
      onTap: _showManualAddDialog,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.2))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add, color: color), const Text(" Ajouter un membre")]),
      ),
    );
  }

  void _showManualAddDialog() {
    final name = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Nouveau membre"),
        content: TextField(controller: name, decoration: const InputDecoration(hintText: "Nom complet")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("Annuler")),
          ElevatedButton(onPressed: () {
            if (name.text.isNotEmpty) {
              setState(() => _members.add(Member(id: DateTime.now().toString(), name: name.text)));
              Navigator.pop(c);
            }
          }, child: const Text("Ajouter")),
        ],
      ),
    );
  }
}