import 'package:flutter/material.dart';
import '../models/group.dart';
import '../widgets/member_card.dart';

class GroupDetailScreen extends StatelessWidget {
  final Group group;

  // Constructeur
  GroupDetailScreen({required this.group});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(group.name),
      ),
      body: group.members.isEmpty
          ? const Center(
              child: Text(
                "Aucun membre pour l'instant",
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: group.members.length,
              itemBuilder: (context, index) {
                final member = group.members[index];
                return MemberCard(member: member);
              },
            ),
    );
  }
}
