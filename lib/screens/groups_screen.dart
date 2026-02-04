import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/tontine_service.dart';
import '../models/tontine.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final TontineService _tontineService = TontineService();
  bool _isLoading = true;
  List<Tontine> _allTontines = [];

  @override
  void initState() {
    super.initState();
    _fetchTontines();
  }

  Future<void> _fetchTontines() async {
    setState(() => _isLoading = true);
    final results = await _tontineService.getMyTontines();
    setState(() {
      _allTontines = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    const darkColor = Color(0xFF0F172A);

    // Filtrage des données selon le statut provenant du Back
    final activeTontines = _allTontines.where((t) => t.status != 'finished').toList();
    final finishedTontines = _allTontines.where((t) => t.status == 'finished').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text("Mes Tontines",
            style: TextStyle(color: darkColor, fontWeight: FontWeight.bold)),
          bottom: TabBar(
            labelColor: primaryColor,
            unselectedLabelColor: const Color(0xFF64748B),
            indicatorColor: primaryColor,
            tabs: [
              Tab(text: "En cours (${activeTontines.length})"),
              Tab(text: "Terminées (${finishedTontines.length})")
            ],
          ),
        ),
        body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              children: [
                _buildTontineList(activeTontines, primaryColor, false),
                _buildTontineList(finishedTontines, Colors.grey, true),
              ],
            ),
      ),
    );
  }

  Widget _buildTontineList(List<Tontine> tontines, Color color, bool isFinished) {
    if (tontines.isEmpty) {
      return Center(child: Text("Aucune tontine ${isFinished ? 'terminée' : 'en cours'}"));
    }
    return RefreshIndicator(
      onRefresh: _fetchTontines,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: tontines.length,
        itemBuilder: (context, index) {
          final tontine = tontines[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildDetailedGroupCard(
              context,
              tontine: tontine,
              color: color,
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailedGroupCard(BuildContext context, {
    required Tontine tontine,
    required Color color,
  }) {
    bool isFinished = tontine.status == 'finished';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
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
                    Expanded(
                      child: Text(tontine.name,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                        color: isFinished ? Colors.grey : Colors.black)),
                    ),
                    _miniBadge(tontine.status.toUpperCase(), isFinished ? Colors.grey : color),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (tontine.currentTurn ?? 0) / 10, // À adapter selon ton calcul de membres
                  backgroundColor: color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoColumn("Montant", "${tontine.amount} F"),
                    _infoColumn("Cycle", "${tontine.frequencyDays} jrs"),
                    _infoColumn("Statut", tontine.status),
                  ],
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => context.push('/home/group_detail', extra: tontine),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isFinished ? Colors.orange.withOpacity(0.1) : color.withOpacity(0.05),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
              ),
              child: Center(
                child: Text(
                  isFinished ? "🔄 REDÉMARRER UN CYCLE" : "Membres & Paiements",
                  style: TextStyle(
                    color: isFinished ? Colors.orange[800] : color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Widgets de support (Identiques à ta version mais propres) ---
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