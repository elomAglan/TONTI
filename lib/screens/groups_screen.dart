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
    if (!mounted) return;
    setState(() => _isLoading = true);

    final results = await _tontineService.getMyTontines();

    if (mounted) {
      setState(() {
        _allTontines = results;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    const darkColor = Color(0xFF0F172A);

    final activeTontines = _allTontines.where((t) => t.status != 'completed').toList();
    final finishedTontines = _allTontines.where((t) => t.status == 'completed').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            "Mes Tontines",
            style: TextStyle(color: darkColor, fontWeight: FontWeight.bold),
          ),
          bottom: TabBar(
            labelColor: primaryColor,
            unselectedLabelColor: const Color(0xFF64748B),
            indicatorColor: primaryColor,
            indicatorWeight: 3,
            tabs: [
              Tab(text: "En cours (${activeTontines.length})"),
              Tab(text: "Terminées (${finishedTontines.length})"),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: primaryColor))
            : TabBarView(
                children: [
                  _buildTontineList(activeTontines, primaryColor, false),
                  _buildTontineList(finishedTontines, Colors.green, true),
                ],
              ),
      ),
    );
  }

  Widget _buildTontineList(List<Tontine> tontines, Color color, bool isFinished) {
    if (tontines.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open_rounded, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              "Aucune tontine ${isFinished ? 'terminée' : 'en cours'}",
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _fetchTontines,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: tontines.length,
        itemBuilder: (context, index) {
          // Animation d'apparition en cascade
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 400 + (index * 100)),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(offset: Offset(0, 20 * (1 - value)), child: child),
              );
            },
            child: _buildDetailedGroupCard(context, tontine: tontines[index], color: color),
          );
        },
      ),
    );
  }

  Widget _buildDetailedGroupCard(BuildContext context, {required Tontine tontine, required Color color}) {
    final bool isFinished = tontine.status == 'completed';
    final bool isPending = tontine.status == 'pending' || tontine.status == 'not_defined';

    // Correction de la logique de calcul (Dénominateur : membersCount, Numérateur : currentTurn)
    final int totalMembers = (tontine.membersCount > 0) ? tontine.membersCount : 1;
    final int currentTurn = tontine.currentTurn ?? 1;

    double targetProgress = 0.0;
    if (isFinished) {
      targetProgress = 1.0;
    } else if (!isPending) {
      targetProgress = (currentTurn / totalMembers).clamp(0.0, 1.0);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        tontine.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isFinished ? Colors.grey[700] : Colors.black,
                        ),
                      ),
                    ),
                    _miniBadge(
                      tontine.status.toUpperCase(),
                      isFinished ? Colors.green : (isPending ? Colors.orange : color),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Animation du pourcentage et de la barre
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: targetProgress),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.fastOutSlowIn,
                  builder: (context, value, child) {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isPending ? "En attente de démarrage" : "Progression du cycle",
                              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                            ),
                            Text(
                              "${(value * 100).toInt()}%",
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: value,
                          backgroundColor: color.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(isFinished ? Colors.green : color),
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoColumn("POT TOTAL", "${tontine.amount.toInt()} F"),
                    _infoColumn("FRÉQUENCE", "${tontine.frequencyDays} jrs"),
                    _infoColumn("TOUR", isPending ? "0 / $totalMembers" : "$currentTurn / $totalMembers"),
                  ],
                ),
              ],
            ),
          ),

          // Bouton d'action avec effet visuel
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => context.push('/groups/detail', extra: tontine),
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: isFinished ? Colors.green.withValues(alpha: 0.05) : color.withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isFinished ? "VOIR LE RÉSUMÉ" : "DÉTAILS DE LA TONTINE",
                      style: TextStyle(
                        color: isFinished ? Colors.green[700] : color,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, size: 18, color: isFinished ? Colors.green[700] : color),
                  ],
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
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
        ),
      ],
    );
  }

  Widget _miniBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
