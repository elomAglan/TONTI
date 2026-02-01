import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({
    required this.navigationShell,
    Key? key,
  }) : super(key: key ?? const ValueKey<String>('ScaffoldWithNavBar'));

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF6366F1);

    return Scaffold(
      body: navigationShell,
      // BOUTON FLOTTANT "+" POUR L'AJOUT RAPIDE
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/home/create_group'),
        backgroundColor: primaryColor,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      // ON PLACE LE FAB AU CENTRE (OPTIONNEL)
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        backgroundColor: Colors.white,
        elevation: 10,
        indicatorColor: primaryColor.withOpacity(0.1),
        destinations: const [
          NavigationDestination(
            label: 'Accueil',
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: primaryColor),
          ),
          NavigationDestination(
            label: 'Groupes',
            icon: Icon(Icons.grid_view_outlined), // Icône pour les groupes
            selectedIcon: Icon(Icons.grid_view_rounded, color: primaryColor),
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