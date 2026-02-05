import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tontine.dart';
import '../services/tontine_service.dart';

class GroupDetailScreen extends StatefulWidget {
  final Tontine tontine;
  final int? currentUserId;

  const GroupDetailScreen({
    super.key,
    required this.tontine,
    this.currentUserId,
  });

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final TontineService _tontineService = TontineService();
  bool _isLoading = true;
  Map<String, dynamic>? _paymentData;
  int? _actualUserId;

  // Vérifie si l'utilisateur actuel est le créateur (admin)
  bool get isAdmin {
    if (_actualUserId == null) return false;
    return widget.tontine.creatorId.toString() == _actualUserId.toString();
  }

  @override
  void initState() {
    super.initState();
    _loadUserAndStatus();
  }

  // Charge l'ID utilisateur local et l'état de la tontine depuis l'API
  Future<void> _loadUserAndStatus() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final storedId = prefs.getInt('user_id');
      final response = await _tontineService.getPaymentStatus(widget.tontine.id);

      setState(() {
        _actualUserId = storedId;
        _paymentData = (response != null && response is Map && response.containsKey('data'))
            ? response['data']
            : response;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// --- LOGIQUE : DÉMARRAGE (DÉSORMAIS FUSIONNÉ DANS START) ---
   Future<void> _handleStartSequence() async {
     setState(() => _isLoading = true);
     try {
       // Un seul appel suffit : le backend va mélanger (si nécessaire) et démarrer
       final dynamic response = await _tontineService.startTontine(widget.tontine.id);

       // On vérifie le succès de l'opération
       bool isSuccess = false;
       String message = "Erreur lors du démarrage";

       if (response is Map) {
         // On accepte 'success' ou on vérifie le message pour confirmer l'activation
         isSuccess = response['success'] == true;
         message = response['message'] ?? (isSuccess ? "Tontine démarrée !" : message);
       }

       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text(message),
             backgroundColor: isSuccess ? Colors.green : Colors.red,
           ),
         );
       }

       // On recharge les données pour mettre à jour l'UI (le statut passera à 'active')
       await _loadUserAndStatus();

     } catch (e) {
       _showErrorSnackBar("Erreur réseau ou serveur : $e");
     } finally {
       if (mounted) setState(() => _isLoading = false);
     }
   }
  // --- LOGIQUE : REMISE DU POT (CLÔTURE DU TOUR) ---
  Future<void> _handleCloseRound() async {
    setState(() => _isLoading = true);
    try {
      final res = await _tontineService.closeRound(widget.tontine.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? "Pot remis !"),
            backgroundColor: res['success'] ? Colors.green : Colors.red,
          ),
        );
      }
      await _loadUserAndStatus(); // Recharge pour passer au tour suivant
    } catch (e) {
      _showErrorSnackBar("Erreur lors de la remise : $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
    }
  }

  bool _isPotFull() {
    final List<dynamic> members = _paymentData?['members'] ?? [];
    if (members.isEmpty) return false;
    return members.every((m) => m['has_paid'] == true);
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6366F1);
    const darkColor = Color(0xFF0F172A);

    final String currentStatus = (_paymentData?['status'] ?? widget.tontine.status)
        .toString().toLowerCase().trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: darkColor, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.tontine.name,
                style: const TextStyle(color: darkColor, fontSize: 16, fontWeight: FontWeight.bold)),
            if (isAdmin)
              const Text("Mode Organisateur",
                  style: TextStyle(color: primaryColor, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: primaryColor),
            onPressed: _loadUserAndStatus,
          )
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadUserAndStatus,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPotSummary(primaryColor),
                  const SizedBox(height: 25),

                  // Actions Admin : Démarrage
                  if (isAdmin && currentStatus == 'pending') ...[
                    _buildAdminActionCard(
                      title: "Lancer la tontine",
                      desc: "Tirez l'ordre au sort et activez le groupe.",
                      icon: Icons.rocket_launch_rounded,
                      color: primaryColor,
                      buttonText: "TRIER ET DÉMARRER",
                      onTap: _handleStartSequence,
                    ),
                    const SizedBox(height: 25),
                  ],

                  // Actions Admin : Remise du pot
                  if (isAdmin && currentStatus == 'active' && _isPotFull()) ...[
                    _buildAdminActionCard(
                      title: "Pot plein !",
                      desc: "Tout le monde a payé. Remettez les fonds.",
                      icon: Icons.monetization_on_rounded,
                      color: Colors.green,
                      buttonText: "REMETTRE LE POT",
                      onTap: () => _showPayoutDialog(context),
                    ),
                    const SizedBox(height: 25),
                  ],

                  Text(
                    currentStatus == 'active' ? "Cotisations (Tour actuel)" : "Membres du groupe",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 15),
                  ..._buildMemberList(primaryColor, currentStatus),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
      floatingActionButton: (isAdmin && currentStatus == 'active')
        ? FloatingActionButton.extended(
            onPressed: () => _showPaymentSheet(context, primaryColor),
            label: const Text("Valider un paiement", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            icon: const Icon(Icons.add_card_rounded, color: Colors.white),
            backgroundColor: darkColor,
          )
        : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // --- WIDGETS DE COMPOSANTS ---

  Widget _buildPotSummary(Color color) {
    final List<dynamic> members = _paymentData?['members'] ?? [];

    // 1. On compte combien de membres ont déjà payé
    final int paidCount = members.where((m) => m['has_paid'] == true).length;

    // 2. On calcule le montant déjà collecté
    final double collectedAmount = paidCount * widget.tontine.amount;

    // 3. Le montant total attendu (Pot final)
    final double totalExpected = members.length * widget.tontine.amount;

    final String beneficiary = _paymentData?['beneficiary']?['name'] ?? "À déterminer";

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)]),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          // Affiche "20000 / 50000 F" au lieu de juste "50000 F"
          _statMini(
            "Collecté",
            "${collectedAmount.toInt()} / ${totalExpected.toInt()} F",
            color
          ),
          _statMini(
            "Tour N°",
            "${_paymentData?['current_round'] ?? '1'}",
            Colors.orange
          ),
        ]),
        const SizedBox(height: 15),

        // OPTIONNEL : Ajoute une petite barre de progression visuelle pour le pot
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: totalExpected > 0 ? (collectedAmount / totalExpected) : 0,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),

        const Divider(height: 30),
        Row(children: [
          const Icon(Icons.stars, color: Colors.amber, size: 20),
          const SizedBox(width: 10),
          const Text("Bénéficiaire : ", style: TextStyle(color: Colors.grey)),
          Expanded(
            child: Text(
              beneficiary,
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis
            )
          )
        ]),
      ]),
    );
  }

  Widget _statMini(String label, String value, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color))
    ]);
  }

  List<Widget> _buildMemberList(Color color, String status) {
    final List<dynamic> members = _paymentData?['members'] ?? [];

    return members.asMap().entries.map((entry) {
      int index = entry.key;
      var member = entry.value;

      bool hasPaid = member['has_paid'] ?? false;
      bool isMe = member['id'].toString() == _actualUserId.toString();

      // Vérification si le membre est le créateur
      bool memberIsAdmin = member['id'].toString() == widget.tontine.creatorId.toString();

      // Ordre de passage (on utilise le champ pivot ou l'index + 1 par défaut)
      int turnOrder = member['pivot']?['turn_order'] ?? (index + 1);

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)]
        ),
        child: Row(
          children: [
            // 1. Numéro de passage
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  "$turnOrder",
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                ),
              ),
            ),

            // 2. Avatar
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Text(member['name']?[0] ?? "?", style: TextStyle(color: color))
            ),

            const SizedBox(width: 12),

            // 3. Nom et Badge Admin
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${member['name'] ?? 'Inconnu'}${isMe ? " (Moi)" : ""}",
                    style: const TextStyle(fontWeight: FontWeight.w600)
                  ),
                  if (memberIsAdmin)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "ADMIN",
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.orange),
                      ),
                    ),
                ],
              ),
            ),

            // 4. Statut de paiement (si actif)
            if (status == 'active')
              Icon(
                hasPaid ? Icons.check_circle : Icons.pending,
                color: hasPaid ? Colors.green : Colors.orange,
                size: 22,
              )
          ],
        ),
      );
    }).toList();
  }

  Widget _buildAdminActionCard({required String title, required String desc, required IconData icon, required Color color, required String buttonText, required VoidCallback onTap}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
      child: Column(children: [
        Icon(icon, color: color, size: 40),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(desc, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 15),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: onTap, style: ElevatedButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text(buttonText, style: const TextStyle(color: Colors.white)))),
      ]),
    );
  }

  // --- MODALS & DIALOGS ---

  void _showPaymentSheet(BuildContext context, Color color) {
    final List<dynamic> allMembers = _paymentData?['members'] ?? [];
    final unpaidMembers = allMembers.where((m) => m['has_paid'] == false).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Valider un paiement", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              if (unpaidMembers.isEmpty)
                const Padding(padding: EdgeInsets.all(30), child: Text("Toutes les cotisations sont reçues ! 🎉"))
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: unpaidMembers.length,
                    itemBuilder: (context, index) {
                      final member = unpaidMembers[index];
                      return ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(member['name'] ?? "Membre"),
                        trailing: const Icon(Icons.check_circle_outline, color: Colors.green),
                        onTap: () async {
                          // 1. Ouvrir la boîte de dialogue de confirmation
                          final bool? confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: const Text("Confirmation"),
                              content: Text("Confirmez-vous la réception de la cotisation de ${member['name']} ?"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text("ANNULER", style: TextStyle(color: Colors.grey)),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text("CONFIRMER", style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          );

                          // 2. Si l'admin a cliqué sur CONFIRMER
                          if (confirm == true && mounted) {
                            // On ferme d'abord le menu du bas (BottomSheet)
                            Navigator.pop(context);

                            // On lance le chargement
                            setState(() => _isLoading = true);

                            final res = await _tontineService.recordPayment(
                              widget.tontine.id,
                              member['id'],
                              _paymentData?['current_round'] ?? 1
                            );

                            if (res['success']) {
                              // Succès : on recharge les données pour mettre à jour les icônes
                              await _loadUserAndStatus();
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Paiement de ${member['name']} validé !"),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            } else {
                              // Échec : on arrête le chargement et on affiche l'erreur
                              setState(() => _isLoading = false);
                              _showErrorSnackBar(res['message'] ?? "Erreur lors de la validation");
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPayoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Confirmer la remise"),
        content: const Text("Voulez-vous clôturer ce tour et passer au bénéficiaire suivant ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("ANNULER")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _handleCloseRound();
            },
            child: const Text("CONFIRMER"),
          ),
        ],
      ),
    );
  }
}