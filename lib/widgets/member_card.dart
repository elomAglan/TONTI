import 'package:flutter/material.dart';
import '../models/member.dart';

class MemberCard extends StatelessWidget {
  final Member member;

  const MemberCard({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text(member.name),
        trailing: Icon(
          member.hasPaid ? Icons.check_circle : Icons.cancel,
          color: member.hasPaid ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
