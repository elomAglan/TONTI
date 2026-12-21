import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/tontine.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;

  // Initialisation des variables de statistiques
  Map<String, dynamic> _stats = {'total_to_collect': 0, 'recovery_rate': 0, 'late_alerts': 0};

  List<Tontine> _recentTontines = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final data = await DashboardService().getStats();
      if (!mounted) return;

      // L'API peut renvoyer des nombres ou des chaînes ("12") : on normalise
      num asNumber(Object? value) => num.tryParse(value?.toString() ?? '') ?? 0;

      setState(() {
        _stats = {
          'total_to_collect': asNumber(data['total_to_collect']),
          'recovery_rate': asNumber(data['recovery_rate']),
          'late_alerts': asNumber(data['late_alerts']).toInt(),
        };

        if (data['recent_groups'] != null) {
          _recentTontines = (data['recent_groups'] as List)
              .whereType<Map<String, dynamic>>()
              .map(Tontine.fromJson)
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
      }
    }
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Se déconnecter ?"),
        content: const Text("Vous devrez saisir à nouveau votre numéro et votre mot de passe."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("ANNULER")),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("SE DÉCONNECTER")),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService().logout();
    if (mounted) context.go('/login');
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
          style: TextStyle(color: darkColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          _buildNotificationIcon(darkColor, (_stats['late_alerts'] ?? 0) > 0),
          IconButton(
            tooltip: "Se déconnecter",
            icon: const Icon(Icons.logout_rounded, color: darkColor),
            onPressed: _confirmLogout,
          ),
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
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Cartes Statistiques ---
                    Row(
                      children: [
                        _statCard(
                          "À recevoir",
                          "${_stats['total_to_collect']} F",
                          primaryColor,
                          Icons.account_balance_wallet_rounded,
                        ),
                        const SizedBox(width: 12),
                        _statCard(
                          "Recouvrement",
                          "${_stats['recovery_rate']}%",
                          secondaryColor,
                          Icons.verified_user_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),

                    _buildSectionTitle(darkColor, "Actions rapides"),
                    const SizedBox(height: 12),
                    _buildQuickActions(context, primaryColor),
                    const SizedBox(height: 25),

                    if ((_stats['late_alerts'] ?? 0) > 0) _buildAlertBanner(warningColor, _stats['late_alerts']),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionTitle(darkColor, "Mes tontines"),
                        TextButton(onPressed: () => context.go('/groups'), child: const Text("Voir tout")),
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
                        itemBuilder: (context, index) =>
                            _buildGroupCard(context, tontine: _recentTontines[index], accentColor: primaryColor),
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  // --- WIDGETS DE COMPOSANTS ---

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEDF2F7)),
        ),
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

  Widget _buildGroupCard(BuildContext context, {required Tontine tontine, required Color accentColor}) {
    final int membersCount = tontine.membersCount > 0 ? tontine.membersCount : 1;
    final int currentTurn = tontine.currentTurn ?? 1;
    final int paidCount = tontine.paidCount;

    final double collectedAmount = paidCount * tontine.amount;
    final double totalExpected = membersCount * tontine.amount;
    final double progress = (collectedAmount / totalExpected).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEDF2F7)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  tontine.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _badge(tontine.status, accentColor),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statMiniDashboard("Collecté", "${collectedAmount.toInt()} / ${totalExpected.toInt()} F", accentColor),
              _statMiniDashboard("Tour N°", "$currentTurn", Colors.orange),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: accentColor.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Icon(Icons.stars, color: Colors.amber, size: 18),
              const SizedBox(width: 6),
              const Text("Bénéficiaire: ", style: TextStyle(color: Colors.grey, fontSize: 12)),
              Expanded(
                child: Text(
                  tontine.beneficiaryName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () => context.push('/home/group_detail', extra: tontine),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: const Text("Détails", style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- HELPERS GRAPHIQUES ---

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _statMiniDashboard(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(
          value,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, Color primary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _actionBtn(context, "Nouveau", Icons.add_circle_outline, primary, '/home/create_group'),
        _actionBtn(context, "Groupes", Icons.grid_view, primary, '/groups'),
        _actionBtn(context, "Membres", Icons.people, primary, '/members'),
        _actionBtn(context, "Stats", Icons.bar_chart, primary, '/home/reports'),
      ],
    );
  }

  Widget _actionBtn(BuildContext context, String label, IconData icon, Color color, String route) {
    return Column(
      children: [
        IconButton.filledTonal(
          // Sous-pages de l'accueil empilées ; autres onglets : changement d'onglet
          onPressed: () => route.startsWith('/home/') ? context.push(route) : context.go(route),
          icon: Icon(icon, color: color),
        ),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _buildAlertBanner(Color color, int count) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(Icons.warning, color: color),
          const SizedBox(width: 10),
          Text(
            "$count retard(s) détecté(s) !",
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationIcon(Color color, bool hasAlert) {
    return Stack(
      children: [
        Icon(Icons.notifications_none, color: color, size: 28),
        if (hasAlert)
          Positioned(
            right: 0,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSectionTitle(Color color, String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Text("Aucune tontine active", style: TextStyle(color: Colors.grey)),
      ),
    );
  }
}
