import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/tontine.dart';
import '../services/tontine_service.dart';

class GroupListScreen extends StatefulWidget {
  const GroupListScreen({super.key});

  @override
  State<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends State<GroupListScreen> {
  final TontineService _tontineService = TontineService();
  bool _isLoading = true;
  List<Tontine> _tontines = [];

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    setState(() => _isLoading = true);
    try {
      final groups = await _tontineService.getMyTontines();
      setState(() {
        _tontines = groups;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : ${e.toString()}")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sélectionner une tontine"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadGroups,
              child: _tontines.isEmpty
                  ? const Center(child: Text("Aucune tontine trouvée"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _tontines.length,
                      itemBuilder: (context, index) {
                        final tontine = _tontines[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const Icon(Icons.history, color: Colors.indigo),
                            title: Text(tontine.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: const Text("Voir l'historique des activités"),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              // Navigation vers la sous-route 'detail' définie dans AppRouter
                              context.go('/history_global/detail', extra: tontine);
                            },
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}