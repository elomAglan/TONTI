import 'member.dart';

class Group {
  final String name;
  final double totalAmount;
  final List<Member> members;
  final int cycleDays;
  bool isFinished;

  Group({
    required this.name,
    required this.totalAmount,
    required this.members,
    this.cycleDays = 30,
    this.isFinished = false,
  });
}