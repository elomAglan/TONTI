class Member {
  final String id;
  final String name;
  final String? phoneNumber;
  final bool isVirtual;
  bool hasPaid;

  Member({
    required this.id,
    required this.name,
    this.phoneNumber,
    this.isVirtual = false,
    this.hasPaid = false,
  });
}