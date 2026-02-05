import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/history_service.dart';
import '../models/tontine.dart';

class HistoryScreen extends StatefulWidget {
  final Tontine tontine;
  const HistoryScreen({super.key, required this.tontine});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HistoryService _historyService = HistoryService();
  bool _isLoading = true;
  List<dynamic> _historyItems = [];

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await _historyService.getTontineHistory(widget.tontine.id);
      if (mounted) {
        setState(() {
          _historyItems = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- LOGIQUE VISUELLE ---
  IconData _getIcon(String type) {
    switch (type.toLowerCase()) {
      case 'payment': return Icons.account_balance_wallet_rounded;
      case 'payout': return Icons.emoji_events_rounded;
      case 'penalty': return Icons.gavel_rounded;
      default: return Icons.history;
    }
  }

  Color _getColor(String type) {
    switch (type.toLowerCase()) {
      case 'payment': return Colors.green;
      case 'payout': return Colors.orange;
      case 'penalty': return Colors.red;
      default: return Colors.blueGrey;
    }
  }

  String _formatDate(dynamic dateData) {
    try {
      if (dateData == null) return "--:--";
      DateTime dt = dateData is String ? DateTime.parse(dateData) : dateData;
      return DateFormat('dd MMM, HH:mm').format(dt);
    } catch (e) {
      return "Date invalide";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text("Historique: ${widget.tontine.name}"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchHistory,
              child: _historyItems.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _historyItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = _historyItems[index];
                        final type = item['type'] ?? 'info';
                        final color = _getColor(type);

                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(_getIcon(type), color: color),
                            ),
                            title: Text(
                              item['description'] ?? "Aucune description",
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            subtitle: Text(_formatDate(item['created_at'])),
                            trailing: item['amount'] != null
                                ? Text(
                                    "${item['amount']} F",
                                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text("Aucun historique pour ce groupe"));
  }
}