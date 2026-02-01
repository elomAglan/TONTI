import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({
    required this.navigationShell,
    Key? key,
  }) : super(key: key ?? const ValueKey<String>('ScaffoldWithNavBar'));

  final StatefulNavigationShell navigationShell;

  void _onTap(BuildContext context, int index) {
    // Index 2 est le bouton "+" physique. On ne change pas de branche, on ouvre une page.
    if (index == 2) {
      context.push('/home/create_group');
      return;
    }

    // On calcule l'index de la branche GoRouter :
    // Si l'utilisateur clique sur 0 ou 1, l'index reste 0 ou 1.
    // Si l'utilisateur clique sur 3 (Membres), on va à la branche 2.
    // Si l'utilisateur clique sur 4 (Historique), on va à la branche 3.
    int targetIndex = index > 2 ? index - 1 : index;

    navigationShell.goBranch(
      targetIndex,
      initialLocation: targetIndex == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF6366F1);

    // Synchronisation de l'indicateur visuel
    int getVisualIndex() {
      int currentIndex = navigationShell.currentIndex;
      return currentIndex >= 2 ? currentIndex + 1 : currentIndex;
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: getVisualIndex(),
        onDestinationSelected: (index) => _onTap(context, index),
        backgroundColor: Colors.white,
        elevation: 8,
        indicatorColor: primaryColor.withOpacity(0.1),
        destinations: const [
          NavigationDestination(
            label: 'Accueil',
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: primaryColor),
          ),
          NavigationDestination(
            label: 'Groupes',
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded, color: primaryColor),
          ),
          // Index Visuel 2
          NavigationDestination(
            label: 'Nouveau',
            icon: CircleAvatar(
              backgroundColor: primaryColor,
              child: Icon(Icons.add, color: Colors.white),
            ),
          ),
          NavigationDestination(
            label: 'Membres',
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded, color: primaryColor),
          ),
          NavigationDestination(
            label: 'Historique',
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded, color: primaryColor),
          ),
        ],
      ),
    );
  }
}