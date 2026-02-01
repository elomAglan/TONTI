import 'member.dart';

class Group {
  final String name;
  final double totalAmount;
  final List<Member> members;

  Group({required this.name, required this.totalAmount, required this.members});
}
