import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    const darkColor = Color(0xFF0F172A);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Historique des flux",
          style: TextStyle(color: darkColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded, color: darkColor),
            onPressed: () {}, // Ajouter un filtre par date ou par groupe
          ),
        ],
      ),
      body: Column(
        children: [
          _buildPeriodSelector(primaryColor),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 10,
              itemBuilder: (context, index) {
                // Alternance factice pour l'exemple entre Entrée et Sortie
                bool isGain = index % 3 == 0;
                return _buildHistoryItem(isGain, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  // Sélecteur de période (Mois en cours, Précédent, etc.)
  Widget _buildPeriodSelector(Color primary) {
    return Container(
      height: 60,
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          _filterChip("Tout", true, primary),
          _filterChip("Cotisations", false, primary),
          _filterChip("Bénéfices", false, primary),
          _filterChip("Retards", false, primary),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool isSelected, Color primary) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isSelected ? primary : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isSelected ? primary : Colors.grey[300]!),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[600],
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryItem(bool isGain, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isGain ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isGain ? Icons.arrow_downward_rounded : Icons.payments_rounded,
            color: isGain ? Colors.green : Colors.orange,
            size: 20,
          ),
        ),
        title: Text(
          isGain ? "Réception Tontine" : "Cotisation versée",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Tontine : Commerce - Tour #${index + 1}"),
            const SizedBox(height: 4),
            Text("12 Janv 2024 • 14:30", style: TextStyle(fontSize: 11, color: Colors.grey[500])),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "${isGain ? '+' : '-'} 50.000 F",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isGain ? Colors.green : Colors.redAccent,
              ),
            ),
            const Text("Validé", style: TextStyle(fontSize: 10, color: Colors.blueGrey)),
          ],
        ),
      ),
    );
  }
}