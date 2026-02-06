import 'package:flutter/material.dart';
import '../models/member.dart';
import '../services/contact_service.dart'; // On importe le nouveau service

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key}); // Plus besoin de passer la liste en paramètre

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final ContactService _contactService = ContactService();

  List<Member> _allMembers = []; // La source de vérité
  List<Member> _filteredMembers = []; // La liste affichée (filtrée)
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData(); // On charge les données au démarrage
  }

  // Fonction pour appeler le service
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _contactService.getMyNetworkContacts();
      setState(() {
        _allMembers = data;
        _filteredMembers = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint("Erreur chargement membres: $e");
    }
  }

  void _filterMembers(String query) {
    setState(() {
      _filteredMembers = _allMembers
          .where((m) => m.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Mes Contacts Tontine",
            style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterMembers,
              decoration: InputDecoration(
                hintText: "Rechercher un membre...",
                prefixIcon: const Icon(Icons.search, color: primaryColor),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator()) // Loader pendant l'appel API
                : _filteredMembers.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadData, // Tirer vers le bas pour actualiser
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredMembers.length,
                          itemBuilder: (context, index) {
                            return _buildMemberCard(_filteredMembers[index], primaryColor);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  // ... (Garder les méthodes _buildMemberCard, _buildEmptyState et _showMemberDetails identiques)

  Widget _buildMemberCard(Member member, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: color.withOpacity(0.1),
          child: Text(member.name.isNotEmpty ? member.name[0].toUpperCase() : "?",
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(member.phoneNumber ?? "Pas de numéro", style: TextStyle(color: Colors.grey[600])),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () => _showMemberDetails(member),
      ),
    );
  }

  Widget _buildEmptyState() {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: 400,
          // CORRECTION : On utilise Alignment.center (la position)
          // et non Center() (le widget)
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_off_outlined, size: 80, color: Colors.grey[300]),
              const SizedBox(height: 16),
              const Text(
                "Aucun membre trouvé",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

  void _showMemberDetails(Member member) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(member.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(member.phoneNumber ?? "Numéro masqué"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Fermer"),
            )
          ],
        ),
      ),
    );
  }
}