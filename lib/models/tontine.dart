class Tontine {
  final int id;
  final String name;
  final double amount;
  final int frequencyDays;
  final String status;
  final int creatorId;
  final int? currentTurn;
  final int membersCount;

  Tontine({
    required this.id,
    required this.name,
    required this.amount,
    required this.frequencyDays,
    required this.status,
    required this.creatorId,
    this.currentTurn,
    this.membersCount = 1,
  });

  factory Tontine.fromJson(Map<String, dynamic> json) {
    // On extrait la liste des utilisateurs si elle existe
    // Ton Laravel envoie 'users' d'après ton code source
    final dynamic usersData = json['users'] ?? json['members'];

    // On détermine le nombre de membres :
    // 1. Soit via une clé de comptage direct (users_count ou members_count)
    // 2. Soit en comptant la longueur de la liste extraite ci-dessus
    // 3. Sinon par défaut 1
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
    };
  }
}