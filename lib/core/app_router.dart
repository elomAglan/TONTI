import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'session.dart';

// Modèles
import '../models/tontine.dart';

// Écrans
import '../screens/splash_screen.dart';
import '../screens/welcome_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/groups_screen.dart';
import '../screens/create_group_screen.dart';
import '../screens/group_detail_screen.dart';
import '../screens/history_screen.dart';
import '../screens/group_list_screen.dart';
import '../screens/members_screen.dart';
import '../screens/reports_screen.dart';

// Widgets
import '../widgets/scaffold_with_navbar.dart';

/// Pages accessibles sans être connecté.
const publicLocations = {'/splash', '/', '/login', '/register'};

/// Garde d'authentification du routeur :
/// - sans session, toute page privée renvoie vers /login ;
/// - avec une session, l'accueil et les pages de connexion mènent au tableau de bord.
Future<String?> authRedirect(String location, SessionStore store) async {
  if (location == '/splash') return null;
  final loggedIn = await store.isLoggedIn;
  final isPublic = publicLocations.contains(location);
  if (!loggedIn && !isPublic) return '/login';
  if (loggedIn && isPublic) return '/home';
  return null;
}

class AppRouter {
  // Clé globale pour le navigateur racine (permet d'afficher des dialogues partout)
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    initialLocation: '/splash',
    navigatorKey: _rootNavigatorKey,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) => authRedirect(state.matchedLocation, session),
    routes: [
      // =============================================================
      // ROUTES HORS NAVIGATION BAR (Auth, Splash, etc.)
      // =============================================================
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/', builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),

      // =============================================================
      // STRUCTURE PRINCIPALE AVEC NAVBAR (ShellRoute)
      // =============================================================
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          // Utilise le widget personnalisé pour afficher la barre de navigation
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // -----------------------------------------------------------
          // BRANCHE 0 : ACCUEIL (Dashboard)
          // -----------------------------------------------------------
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  // Sous-route : Détails d'une tontine depuis l'accueil
                  GoRoute(
                    path: 'group_detail',
                    builder: (context, state) {
                      final tontine = state.extra as Tontine?;
                      if (tontine == null) return _errorPage("Données manquantes");
                      return GroupDetailScreen(tontine: tontine);
                    },
                  ),
                  // Sous-route : Créer un groupe
                  GoRoute(path: 'create_group', builder: (context, state) => const CreateGroupScreen()),
                  // Sous-route : Rapports et Statistiques
                  GoRoute(path: 'reports', builder: (context, state) => const ReportsScreen()),
                  // Sous-route : Historique spécifique d'une tontine
                  GoRoute(
                    path: 'history',
                    builder: (context, state) {
                      final tontine = state.extra as Tontine?;
                      if (tontine == null) return _errorPage("Tontine manquante");
                      return HistoryScreen(tontine: tontine);
                    },
                  ),
                ],
              ),
            ],
          ),

          // -----------------------------------------------------------
          // BRANCHE 1 : MES GROUPES (Gestion des tontines)
          // -----------------------------------------------------------
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/groups',
                builder: (context, state) => const GroupsScreen(),
                routes: [
                  GoRoute(
                    path: 'detail',
                    builder: (context, state) {
                      final tontine = state.extra as Tontine?;
                      if (tontine == null) return _errorPage("Données manquantes");
                      return GroupDetailScreen(tontine: tontine);
                    },
                  ),
                ],
              ),
            ],
          ),

          // -----------------------------------------------------------
          // BRANCHE 2 : MEMBRES (Annuaire des contacts)
          // -----------------------------------------------------------
          StatefulShellBranch(
            routes: [GoRoute(path: '/members', builder: (context, state) => const MembersScreen())],
          ),

          // -----------------------------------------------------------
          // BRANCHE 3 : HISTORIQUE (Global)
          // -----------------------------------------------------------
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history_global',
                builder: (context, state) => const GroupListScreen(),
                routes: [
                  GoRoute(
                    path: 'detail',
                    builder: (context, state) {
                      final tontine = state.extra as Tontine?;
                      if (tontine == null) return _errorPage("Tontine manquante");
                      return HistoryScreen(tontine: tontine);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    // Gestion des erreurs de route (Page 404)
    errorBuilder: (context, state) => Scaffold(body: Center(child: Text('Page non trouvée : ${state.error}'))),
  );

  // Helper pour afficher une page d'erreur simple en cas de données manquantes (extra nul)
  static Widget _errorPage(String message) {
    return Scaffold(
      appBar: AppBar(title: const Text("Erreur")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(message, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
