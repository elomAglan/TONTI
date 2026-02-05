import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/tontine.dart';
import '../services/dashboard_service.dart'; // Utilisation du nouveau service

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;

  // Statistiques initiales
  Map<String, dynamic> _stats = {
    'total_to_collect': 0,
    'recovery_rate': 0,
    'late_alerts': 0,
  };

  List<Tontine> _recentTontines = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  /// Charge les données depuis le DashboardService
  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      // Appel au nouveau service dédié au Dashboard
      final data = await DashboardService().getStats();

      if (!mounted) return;

      setState(() {
        // Mise à jour des compteurs (sécurisée avec des valeurs par défaut)
        _stats = {
          'total_to_collect': data['total_to_collect'] ?? 0,
          'recovery_rate': data['recovery_rate'] ?? 0,
          'late_alerts': data['late_alerts'] ?? 0,
        };

        // Conversion de la liste JSON en objets Tontine
        if (data['active_groups'] != null && data['active_groups'] is List) {
          _recentTontines = (data['active_groups'] as List)
              .map((json) => Tontine.fromJson(json))
              .toList();
        } else {
          _recentTontines = [];
        }

        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Erreur Dashboard: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Erreur de connexion au serveur"),
            backgroundColor: Colors.redAccent,
            action: SnackBarAction(
              label: "Réessayer",
              textColor: Colors.white,
              onPressed: _loadDashboardData,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    const secondaryColor = Color(0xFF10B981);
    const darkColor = Color(0xFF0F172A);
    const warningColor = Color(0xFFF59E0B);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Tableau de bord",
          style: TextStyle(color: darkColor, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          _buildNotificationIcon(darkColor, (_stats['late_alerts'] ?? 0) > 0),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        color: primaryColor,
        child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- CARTES DE STATISTIQUES ---
                  Row(
                    children: [
                      _statCard("À recevoir", "${_stats['total_to_collect']} F", primaryColor, Icons.account_balance_wallet_rounded),
                      const SizedBox(width: 12),
                      _statCard("Recouvrement", "${_stats['recovery_rate']}%", secondaryColor, Icons.verified_user_rounded),
                    ],
                  ),
                  const SizedBox(height: 25),

                  _buildSectionTitle(darkColor, "Actions rapides"),
                  const SizedBox(height: 12),
                  _buildQuickActions(context, primaryColor),
                  const SizedBox(height: 25),

                  // --- BANNIÈRE D'ALERTE (SI RETARD) ---
                  if ((_stats['late_alerts'] ?? 0) > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 25),
                      child: GestureDetector(
                        onTap: () => context.push('/reports'), // Redirige vers les stats/retards
                        child: _buildAlertBanner(warningColor, _stats['late_alerts']),
                      ),
                    ),

                  // --- LISTE DES TONTINES ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSectionTitle(darkColor, "Mes tontines"),
                      TextButton(
                        onPressed: () => context.push('/groups'),
                        child: const Text("Voir tout", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),

                  if (_recentTontines.isEmpty)
                    _buildEmptyState()
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _recentTontines.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        return _buildGroupCard(
                          context,
                          tontine: _recentTontines[index],
                          accentColor: primaryColor,
                        );
                      },
                    ),
                  const SizedBox(height: 100), // Espace pour le scroll
                ],
              ),
            ),
      ),
    );
  }

  // --- COMPOSANTS UI ---

Widget _buildGroupCard(BuildContext context, {required Tontine tontine, required Color accentColor}) {
    // Correction : on utilise ?? 0 pour s'assurer que current n'est pas nul
    final members = tontine.membersCount > 0 ? tontine.membersCount : 1;
    final current = tontine.currentTurn ?? 0; // Ajout du ?? 0 ici
    final progress = (current / members).clamp(0.0, 1.0);

    // Si l'utilisateur est le créateur (ID stocké localement ou récupéré)
    final bool isAdmin = tontine.creatorId != null;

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
                    Text(tontine.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
                    const SizedBox(height: 2),
                    Text("${tontine.membersCount} membres", style: const TextStyle(color: Color(0xFF718096), fontSize: 12)),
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
              Text("Tour actuel : $current", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              Text("${(progress * 100).toInt()}%", style: TextStyle(fontWeight: FontWeight.bold, color: accentColor)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFFEDF2F7),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _infoDetail("Cotisation", "${tontine.amount.toInt()} F"),
              const Spacer(),
              _infoDetail("Statut", tontine.status.toUpperCase()),
              const Spacer(),
              ElevatedButton(
                onPressed: () => context.push('/home/group_detail', extra: tontine),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                child: Text(isAdmin ? "Gérer" : "Détails"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.layers_clear_outlined, size: 50, color: Colors.grey[400]),
            const SizedBox(height: 10),
            Text("Aucune tontine active pour le moment", style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  // --- STYLING HELPERS ---

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFEDF2F7))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Color(0xFF718096), fontSize: 11)),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, Color primary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _actionBtn(context, "Nouveau", Icons.add_circle_outline_rounded, primary, '/home/create_group'),
        _actionBtn(context, "Groupes", Icons.grid_view_rounded, primary, '/groups'),
        _actionBtn(context, "Membres", Icons.people_alt_outlined, primary, '/members'),
        _actionBtn(context, "Stats", Icons.bar_chart_rounded, primary, '/reports'),
      ],
    );
  }

  Widget _actionBtn(BuildContext context, String label, IconData icon, Color color, String route) {
    return Column(
      children: [
        InkWell(
          onTap: () => context.push(route),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 60, width: 60,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEDF2F7))),
            child: Icon(icon, color: color, size: 26),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildAlertBanner(Color color, int count) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.2))),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text("$count membre(s) en retard de paiement !", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
          const Icon(Icons.chevron_right, size: 16),
        ],
      ),
    );
  }

  Widget _buildNotificationIcon(Color color, bool hasAlert) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.notifications_none_rounded, color: color),
          onPressed: () {}
        ),
        if (hasAlert)
          Positioned(
            right: 12, top: 12,
            child: Container(
              height: 8, width: 8,
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle, // <-- LA CORRECTION EST ICI
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          )
      ],
    );
  }

  Widget _buildSectionTitle(Color color, String title) {
    return Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color));
  }

  Widget _infoDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF718096))),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(text.toUpperCase(), style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }
}