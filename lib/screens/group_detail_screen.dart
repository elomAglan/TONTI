import 'package:flutter/material.dart';
import '../models/group.dart';
import '../models/member.dart';
import 'create_group_screen.dart';

class GroupDetailScreen extends StatelessWidget {
  final Group group;

  const GroupDetailScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    const darkColor = Color(0xFF0F172A);
    const warningColor = Color(0xFFF59E0B);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: darkColor,
        iconTheme: const IconThemeData(color: darkColor),
        title: Text(group.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (group.isFinished)
            IconButton(
              icon: const Icon(Icons.restart_alt, color: primaryColor),
              onPressed: () => _openRestartFlow(context),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (group.isFinished) _buildFinishBanner(context, primaryColor),
            _buildTourSummary(primaryColor, group.totalAmount),
            const SizedBox(height: 25),
            const Text("Statut des paiements", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            // Utilisation de ta tuile de paiement avec l'état dynamique
            ...group.members.map((member) => _memberPaymentTile(
                member.name,
                group.isFinished ? "Terminé" : "En attente",
                group.isFinished ? Colors.green : warningColor,
                group.isFinished
            )),
            const SizedBox(height: 100),
          ],
        ),
      ),
      // Le bouton d'encaissement (ta logique) ne s'affiche que si ce n'est pas fini
      floatingActionButton: group.isFinished
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showPaymentSheet(context, primaryColor),
              label: const Text("Encaisser un paiement", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              icon: const Icon(Icons.add_card_rounded, color: Colors.white),
              backgroundColor: darkColor,
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // --- TA LOGIQUE D'ENCAISSEMENT (MODALE) ---
  void _showPaymentSheet(BuildContext context, Color color) {
    final double cotisationMax = group.totalAmount / (group.members.isEmpty ? 1 : group.members.length);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        Member? membreSelectionne;
        double montantSaisi = 0;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            bool estTropEleve = montantSaisi > cotisationMax;
            bool peutValider = membreSelectionne != null && montantSaisi > 0 && !estTropEleve;

            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                top: 24, left: 24, right: 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Encaisser un paiement", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  if (membreSelectionne == null) ...[
                    const Text("1. Choisissez le membre :", style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        itemCount: group.members.length,
                        itemBuilder: (context, index) {
                          final member = group.members[index];
                          return ListTile(
                            leading: CircleAvatar(child: Text(member.name[0])),
                            title: Text(member.name),
                            onTap: () => setModalState(() => membreSelectionne = member),
                          );
                        },
                      ),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        ActionChip(
                          label: Text(membreSelectionne!.name),
                          avatar: const Icon(Icons.person, size: 16),
                          onPressed: () => setModalState(() => membreSelectionne = null),
                        ),
                        const SizedBox(width: 8),
                        const Text("est sélectionné(e)", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text("2. Entrez le montant reçu :", style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 10),
                    TextField(
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: "Montant (Max: ${cotisationMax.toInt()} F)",
                        errorText: estTropEleve ? "Le montant dépasse la cotisation !" : null,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.money),
                      ),
                      onChanged: (value) => setModalState(() => montantSaisi = double.tryParse(value) ?? 0),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: peutValider ? color : Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: peutValider ? () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Paiement de ${montantSaisi.toInt()} F validé pour ${membreSelectionne!.name}"))
                          );
                        } : null,
                        child: const Text("Confirmer le paiement", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- LOGIQUE DE REDÉMARRAGE ---
  void _openRestartFlow(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateGroupScreen(existingGroup: group),
      ),
    );
  }

  // --- UI COMPONENTS ---
  Widget _buildFinishBanner(BuildContext context, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Text("🎉 Cycle terminé avec succès !",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("Tous les bénéficiaires ont été servis.",
              style: TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => _openRestartFlow(context),
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text("Redémarrer un nouveau tour",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildTourSummary(Color color, double total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _statMini("Objectif Tour", "${total.toInt()} F", color),
          _statMini("Statut", group.isFinished ? "Terminé" : "En cours",
              group.isFinished ? Colors.green : Colors.orange),
        ],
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

  Widget _memberPaymentTile(String name, String status, Color color, bool isPaid) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Text(name[0], style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold))),
          Icon(
            isPaid ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isPaid ? const Color(0xFF10B981) : Colors.grey[300],
          ),
        ],
      ),
    );
  }
}