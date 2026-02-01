import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    const darkColor = Color(0xFF0F172A);
    const bgSecondary = Color(0xFFF1F5F9);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          "Performance",
          style: TextStyle(color: darkColor, fontWeight: FontWeight.bold, fontSize: 22)
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1 : CHIFFRES CLÉS ---
            const Text("Vue d'ensemble", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkColor)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatCard("Collecté", "4.2M F", Icons.account_balance_wallet, Colors.blue)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard("Retards", "12%", Icons.warning_amber_rounded, Colors.redAccent)),
              ],
            ),
            const SizedBox(height: 24),

            // --- SECTION 2 : GRAPHIQUE DE RECOUVREMENT ---
            _buildChartSection(primaryColor, darkColor),

            const SizedBox(height: 24),

            // --- SECTION 3 : CLASSEMENT DES MEMBRES ---
            const Text("Membres les plus fiables", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkColor)),
            const SizedBox(height: 16),
            _buildTopMembersList(),

            const SizedBox(height: 30),

            // --- SECTION 4 : ACTIONS ---
            _buildActionButton(darkColor),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget pour les petites cartes de stats (Haut de page)
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            radius: 20,
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // Widget pour simuler un graphique de performance
  Widget _buildChartSection(Color primary, Color dark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Taux de paiement mensuel", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _chartBar("Jan", 40, Colors.grey[200]!),
              _chartBar("Fév", 60, Colors.grey[200]!),
              _chartBar("Mar", 85, primary),
              _chartBar("Avr", 30, Colors.grey[200]!),
            ],
          ),
          const Divider(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _simpleLabel("Membres payés", "24/30"),
              _simpleLabel("Moy. Retard", "1.2j"),
            ],
          )
        ],
      ),
    );
  }

  Widget _chartBar(String label, double height, Color color) {
    return Column(
      children: [
        Container(
          height: height,
          width: 30,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _simpleLabel(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  // Widget pour la liste des meilleurs membres
  Widget _buildTopMembersList() {
    final List<Map<String, String>> tops = [
      {"name": "Awa Diop", "rate": "100%", "status": "Excellent"},
      {"name": "Moussa Koné", "rate": "98%", "status": "Fiable"},
      {"name": "Fatou Ndiaye", "rate": "95%", "status": "Fiable"},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: tops.map((m) => ListTile(
          leading: const Icon(Icons.stars_rounded, color: Colors.amber),
          title: Text(m['name']!, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          subtitle: Text(m['status']!, style: const TextStyle(fontSize: 12)),
          trailing: Text(m['rate']!, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
        )).toList(),
      ),
    );
  }

  // Bouton d'exportation
  Widget _buildActionButton(Color dark) {
    return ElevatedButton.icon(
      onPressed: () {},
      icon: const Icon(Icons.share_rounded, size: 20, color: Colors.white),
      label: const Text("Partager le rapport", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: dark,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}