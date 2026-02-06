import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/dashboard_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _isLoading = true;
  double _recoveryRate = 0;
  int _totalToCollect = 0;
  int _activeGroups = 0;
  int _lateAlerts = 0;

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    try {
      final data = await DashboardService().getStats();
      if (mounted) {
        setState(() {
          // Conversion sécurisée des données
          _recoveryRate = double.tryParse(data['recovery_rate']?.toString() ?? '0') ?? 0.0;
          _totalToCollect = int.tryParse(data['total_to_collect']?.toString() ?? '0') ?? 0;
          _activeGroups = int.tryParse(data['active_groups_count']?.toString() ?? '0') ?? 0;
          _lateAlerts = int.tryParse(data['late_alerts']?.toString() ?? '0') ?? 0;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      // Optionnel : Afficher une SnackBar en cas d'erreur
    }
  }

  @override
  Widget build(BuildContext context) {
    const indigo = Color(0xFF6366F1);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Analyses", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReportData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildHeaderChart(indigo),
                    const SizedBox(height: 25),
                    _buildStatsGrid(),
                    const SizedBox(height: 25),
                    _buildInsightCard(indigo),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderChart(Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          const Text("Recouvrement Global", style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 0,
                    centerSpaceRadius: 70,
                    startDegreeOffset: -90,
                    sections: [
                      PieChartSectionData(
                        value: _recoveryRate.clamp(0, 100),
                        color: color,
                        radius: 20,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: (100 - _recoveryRate).clamp(0, 100),
                        color: color.withOpacity(0.1),
                        radius: 16,
                        showTitle: false,
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "${_recoveryRate.toInt()}%",
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const Text("Payé", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _statItem("En attente", "$_totalToCollect F", Icons.account_balance_wallet, Colors.orange),
        _statItem("Groupes", "$_activeGroups", Icons.groups_rounded, Colors.blue),
        _statItem("Retards", "$_lateAlerts", Icons.warning_amber_rounded, Colors.red),
        _statItem("Statut", _recoveryRate > 80 ? "Excellent" : "Stable", Icons.auto_graph_rounded, Colors.green),
      ],
    );
  }

  Widget _statItem(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDF2F7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildInsightCard(Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline, color: color, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              "Conseil : Automatisez les rappels pour les membres en retard afin d'améliorer votre taux de ${_recoveryRate.toInt()}%.",
              style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}