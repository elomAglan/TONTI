class Member {
  final int id;
  final String name;
  final String? phoneNumber;

  Member({
    required this.id,
    required this.name,
    this.phoneNumber,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      name: json['name'] ?? 'Inconnu',
      phoneNumber: json['phone']?.toString(), // Correspond au 'phone' de Laravel
    );
  }
}