class Tontine {
  final int? id;
  final String name;
  final double amount;
  final int frequencyDays;
  final String status;
  final int? currentTurn;
  final List<TontineUser>? users; // Renommé pour éviter les conflits avec d'autres classes User

  Tontine({
    this.id,
    required this.name,
    required this.amount,
    required this.frequencyDays,
    required this.status,
    this.currentTurn,
    this.users,
  });

  factory Tontine.fromJson(Map<String, dynamic> json) {
    return Tontine(
      id: json['id'],
      name: json['name'] ?? 'Sans nom',
      // Sécurité : transforme String ou Int en Double
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      frequencyDays: json['frequency_days'] ?? 0,
      status: json['status'] ?? 'pending',
      currentTurn: json['current_turn'],
      // Mapping de la relation 'users' envoyée par Laravel
      users: json['users'] != null
          ? (json['users'] as List)
              .map((i) => TontineUser.fromJson(i))
              .toList()
          : null,
    );
  }

  // Méthode utile pour les envois au serveur si besoin
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'frequency_days': frequencyDays,
      'status': status,
    };
  }
}

class TontineUser {
  final int id;
  final String name;
  final String? phone;

  TontineUser({
    required this.id,
    required this.name,
    this.phone
  });

  factory TontineUser.fromJson(Map<String, dynamic> json) {
    return TontineUser(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Inconnu',
      phone: json['phone'],
    );
  }
}