import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/tontine.dart';
import '../services/tontine_service.dart';

class GroupDetailScreen extends StatefulWidget {
  final Tontine tontine;
  const GroupDetailScreen({super.key, required this.tontine});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final TontineService _tontineService = TontineService();
  bool _isLoading = true;
  Map<String, dynamic>? _paymentData;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    setState(() => _isLoading = true);
    final data = await _tontineService.getPaymentStatus(widget.tontine.id!);
    setState(() {
      _paymentData = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    const darkColor = Color(0xFF0F172A);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: darkColor, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(widget.tontine.name, style: const TextStyle(color: darkColor, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: primaryColor),
            onPressed: _loadStatus,
          )
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPotSummary(primaryColor),
                const SizedBox(height: 25),
                const Text("État des paiements (Tour actuel)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                ..._buildMemberList(primaryColor),
              ],
            ),
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPaymentSheet(context, primaryColor),
        label: const Text("Valider un paiement", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add_card_rounded, color: Colors.white),
        backgroundColor: darkColor,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // --- UI : Résumé du pot et bénéficiaire ---
  Widget _buildPotSummary(Color color) {
    final beneficiary = _paymentData?['beneficiary']?['name'] ?? "Non défini";
    final potTotal = _paymentData?['pot_total'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statMini("Pot Total", "$potTotal F", color),
              _statMini("Tour N°", "${_paymentData?['current_round'] ?? 1}", Colors.orange),
            ],
          ),
          const Divider(height: 30),
          Row(
            children: [
              const Icon(Icons.stars, color: Colors.amber),
              const SizedBox(width: 10),
              Text("Bénéficiaire : ", style: TextStyle(color: Colors.grey[600])),
              Text(beneficiary, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  // --- UI : Liste des membres ---
  List<Widget> _buildMemberList(Color color) {
    final List<dynamic> statuses = _paymentData?['payments_status'] ?? [];
    if (statuses.isEmpty) return [const Text("Aucune donnée")];

    return statuses.map((member) {
      bool hasPaid = member['has_paid'] ?? false;
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: hasPaid ? Colors.green.withOpacity(0.3) : Colors.transparent),
        ),
        child: Row(
          children: [
            CircleAvatar(child: Text(member['name'][0])),
            const SizedBox(width: 12),
            Expanded(child: Text(member['name'], style: const TextStyle(fontWeight: FontWeight.bold))),
            Icon(
              hasPaid ? Icons.check_circle : Icons.pending,
              color: hasPaid ? Colors.green : Colors.orange,
            ),
          ],
        ),
      );
    }).toList();
  }

  // --- LOGIQUE : Validation du paiement ---
  void _showPaymentSheet(BuildContext context, Color color) {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView.builder(
        itemCount: widget.tontine.users?.length ?? 0,
        itemBuilder: (context, index) {
          final user = widget.tontine.users![index];
          return ListTile(
            title: Text(user.name),
            trailing: const Icon(Icons.payment),
            onTap: () async {
              Navigator.pop(context);
              final res = await _tontineService.recordPayment(
                widget.tontine.id!,
                user.id,
                _paymentData?['current_round'] ?? 1
              );
              if (res['success']) _loadStatus(); // Rafraîchir après paiement
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'])));
            },
          );
        },
      ),
    );
  }

  Widget _statMini(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}