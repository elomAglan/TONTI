class Tontine {
  final int id;
  final String name;
  final double amount;
  final int frequencyDays;
  final String status;
  final int creatorId;
  final int? currentTurn;
  final int membersCount;

  // NOUVEAUX CHAMPS POUR LES STATS DU DASHBOARD
  final int paidCount;
  final String beneficiaryName;

  Tontine({
    required this.id,
    required this.name,
    required this.amount,
    required this.frequencyDays,
    required this.status,
    required this.creatorId,
    this.currentTurn,
    this.membersCount = 1,
    this.paidCount = 0, // Valeur par défaut
    this.beneficiaryName = "À déterminer", // Valeur par défaut
  });

  factory Tontine.fromJson(Map<String, dynamic> json) {
    final dynamic usersData = json['users'] ?? json['members'];

    int count = 1;
    if (json['users_count'] != null) {
      count = int.tryParse(json['users_count'].toString()) ?? 1;
    } else if (json['members_count'] != null) {
      count = int.tryParse(json['members_count'].toString()) ?? 1;
    } else if (usersData is List) {
      count = usersData.length;
    }

    return Tontine(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Sans nom',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      frequencyDays: int.tryParse(json['frequency_days']?.toString() ?? '0') ?? 0,
      status: json['status'] ?? 'pending',
      creatorId: int.tryParse(json['creator_id']?.toString() ?? '0') ?? 0,
      currentTurn: int.tryParse(json['current_turn']?.toString() ?? json['current_round']?.toString() ?? ''),
      membersCount: count > 0 ? count : 1,

      // MAPPING DES NOUVEAUX CHAMPS (venant du DashboardController Laravel)
      paidCount: int.tryParse(json['paid_count']?.toString() ?? '0') ?? 0,
      beneficiaryName: json['beneficiary_name']?.toString() ?? "À déterminer",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'frequency_days': frequencyDays,
      'status': status,
      'creator_id': creatorId,
      'current_turn': currentTurn,
      'members_count': membersCount,
      'paid_count': paidCount,
      'beneficiary_name': beneficiaryName,
    };
  }
}
