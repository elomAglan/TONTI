import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color(0xFF6366F1);
    final secondaryColor = const Color(0xFF10B981);
    final darkColor = const Color(0xFF0F172A);
    final warningColor = const Color(0xFFF59E0B);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        title: Text(
          "Tableau de bord",
          style: TextStyle(color: darkColor, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: Icon(Icons.notifications_none_rounded, color: darkColor),
                onPressed: () {},
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  height: 8,
                  width: 8,
                  decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                ),
              )
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16, left: 8),
            child: CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=a042581f4e29026704d'), // Exemple de photo
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => {}, // Simulation de refresh
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- STATS GLOBALES (Focus Admin) ---
              Row(
                children: [
                  _statCard("Total à collecter", "2.400.000 F", primaryColor, Icons.account_balance_wallet_rounded),
                  const SizedBox(width: 12),
                  _statCard("Taux de recouvrement", "92%", secondaryColor, Icons.verified_user_rounded),
                ],
              ),

              const SizedBox(height: 25),
              _buildSectionTitle(darkColor, "Actions rapides"),
              const SizedBox(height: 12),
              _buildQuickActions(context, primaryColor),

              const SizedBox(height: 25),
              _buildAlertBanner(warningColor),

              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle(darkColor, "Mes tontines en cours"),
                  TextButton(
                    onPressed: () {},
                    child: Text("Voir tout", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),

              // Carte 1 : Admin (Besoin d'action)
              _buildGroupCard(
                context,
                name: "Tontine Famille - Immo",
                collected: 350000,
                total: 500000, // Objectif du tour
                members: 10,
                nextDate: "05 Mars",
                isAdmin: true,
                accentColor: primaryColor,
              ),
              const SizedBox(height: 16),

              // Carte 2 : Simple membre
              _buildGroupCard(
                context,
                name: "Cercle des Amis",
                collected: 100000,
                total: 100000,
                members: 5,
                nextDate: "Payé",
                isAdmin: false,
                accentColor: secondaryColor,
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(Color color, String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color),
    );
  }

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
          border: Border.all(color: const Color(0xFFEDF2F7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Color(0xFF718096), fontSize: 11, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, Color primary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _actionBtn(context, "Nouveau", Icons.add_circle_outline_rounded, primary, '/create'),
        _actionBtn(context, "Encaisser", Icons.download_rounded, primary, '/collect'),
        _actionBtn(context, "Membres", Icons.people_alt_outlined, primary, '/members'),
        _actionBtn(context, "Rapports", Icons.bar_chart_rounded, primary, '/reports'),
      ],
    );
  }

  Widget _actionBtn(BuildContext context, String label, IconData icon, Color color, String route) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push(route),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEDF2F7)),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF4A5568))),
      ],
    );
  }

  Widget _buildAlertBanner(Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withOpacity(0.1), color.withOpacity(0.05)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.bolt_rounded, color: color, size: 22),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "2 membres n'ont pas encore payé le tour actuel.",
              style: TextStyle(color: Color(0xFF744210), fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, color: color, size: 14),
        ],
      ),
    );
  }

  Widget _buildGroupCard(BuildContext context,
      {required String name,
      required double collected,
      required double total,
      required int members,
      required String nextDate,
      required bool isAdmin,
      required Color accentColor}) {
    final progress = (collected / total).clamp(0.0, 1.0);
    final remaining = total - collected;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEDF2F7)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
                    const SizedBox(height: 2),
                    Text("$members membres actifs", style: const TextStyle(color: Color(0xFF718096), fontSize: 12)),
                  ],
                ),
              ),
              _badge(isAdmin ? "Gestionnaire" : "Membre", isAdmin ? const Color(0xFF6366F1) : const Color(0xFF718096)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(progress == 1.0 ? "Collecte terminée" : "Collecte du tour", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              Text("${(progress * 100).toInt()}%", style: TextStyle(fontWeight: FontWeight.bold, color: progress == 1.0 ? Colors.green : accentColor)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFFEDF2F7),
              valueColor: AlwaysStoppedAnimation<Color>(progress == 1.0 ? Colors.green : accentColor),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _infoDetail("Reste", remaining == 0 ? "Complet" : "${remaining.toInt()} F"),
              const Spacer(),
              _infoDetail("Fin du tour", nextDate),
              const Spacer(),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: progress == 1.0 ? Colors.green : const Color(0xFF1A202C),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: Text(isAdmin ? "Gérer" : "Détails"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF718096))),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D3748))),
      ],
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.8),
      ),
    );
  }
}