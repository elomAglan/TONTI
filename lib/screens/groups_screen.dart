import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/group.dart';
import '../models/member.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    const darkColor = Color(0xFF0F172A);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text("Mes Tontines", style: TextStyle(color: darkColor, fontWeight: FontWeight.bold)),
          bottom: const TabBar(
            labelColor: primaryColor,
            unselectedLabelColor: Color(0xFF64748B),
            indicatorColor: primaryColor,
            indicatorWeight: 3,
            tabs: [Tab(text: "En cours (2)"), Tab(text: "Terminées (1)")],
          ),
        ),
        body: TabBarView(
          children: [
            // --- ONGLET EN COURS ---
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildDetailedGroupCard(
                  context,
                  name: "Épargne Voyage",
                  role: "Gestionnaire",
                  currentBeneficiary: "Awa Diop",
                  progress: 0.75,
                  costPerHead: "50.000 F",
                  frequency: "15 jours",
                  totalTarget: 600000,
                  color: primaryColor,
                  isFinished: false,
                ),
                const SizedBox(height: 16),
                _buildDetailedGroupCard(
                  context,
                  name: "Projet Immobilier",
                  role: "Membre",
                  currentBeneficiary: "Moi",
                  progress: 0.40,
                  costPerHead: "200.000 F",
                  frequency: "30 jours",
                  totalTarget: 1000000,
                  color: const Color(0xFF10B981),
                  isFinished: false,
                ),
              ],
            ),
            // --- ONGLET TERMINÉES ---
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildDetailedGroupCard(
                  context,
                  name: "Tontine d'Urgence 2025",
                  role: "Gestionnaire",
                  currentBeneficiary: "Cycle Terminé",
                  progress: 1.0, // Barre pleine
                  costPerHead: "10.000 F",
                  frequency: "7 jours",
                  totalTarget: 100000,
                  color: Colors.grey, // Couleur neutre pour le passé
                  isFinished: true, // <--- IMPORTANT POUR TON TEST
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedGroupCard(
    BuildContext context, {
    required String name,
    required String role,
    required String currentBeneficiary,
    required double progress,
    required String costPerHead,
    required String frequency,
    required double totalTarget,
    required Color color,
    required bool isFinished,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isFinished ? Colors.transparent : const Color(0xFFE2E8F0)),
        boxShadow: isFinished ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)] : null,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isFinished ? Colors.grey : Colors.black)),
                    if (isFinished)
                      _miniBadge("TERMINÉ", Colors.grey)
                    else
                      _miniBadge(role, color),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(isFinished ? Colors.grey : color),
                  minHeight: 6,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoColumn("Coût/Tête", costPerHead),
                    _infoColumn("Fréquence", frequency),
                    _infoColumn(isFinished ? "Statut" : "Bénéficiaire", currentBeneficiary),
                  ],
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {
              // Création de membres fictifs pour le test
              final List<Member> dummyMembers = [
                Member(id: "m1", name: "Awa Diop", phoneNumber: "90000001"),
                Member(id: "m2", name: "Jean Koffi", phoneNumber: "90000002"),
                Member(id: "m3", name: "Moi", phoneNumber: "90000003"),
              ];

              // On crée l'objet Group avec le statut isFinished passé en paramètre
              final selectedGroup = Group(
                name: name,
                totalAmount: totalTarget,
                members: dummyMembers,
                cycleDays: int.tryParse(frequency.split(' ')[0]) ?? 30,
                isFinished: isFinished, // C'est ici que la magie opère pour le redémarrage
              );

              context.push('/home/group_detail', extra: selectedGroup);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isFinished ? Colors.orange.withOpacity(0.1) : color.withOpacity(0.05),
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
              ),
              child: Center(
                child: Text(
                  isFinished ? "🔄 REDÉMARRER UN CYCLE" : "Membres & Paiements",
                  style: TextStyle(
                    color: isFinished ? Colors.orange[800] : color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _miniBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}