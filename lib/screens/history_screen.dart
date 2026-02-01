import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Historique")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: List.generate(5, (index) {
          return Card(
            child: ListTile(
              title: Text("Tour #${index + 1}"),
              subtitle: Text("Bénéficiaire: Membre ${index + 1}"),
              trailing: Text("5000 FCFA"),
            ),
          );
        }),
      ),
    );
  }
}
