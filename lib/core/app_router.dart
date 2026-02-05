import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Imports des modèles
import '../models/tontine.dart';

// Imports des écrans
import '../screens/splash_screen.dart';
import '../screens/welcome_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/groups_screen.dart';
import '../screens/create_group_screen.dart';
import '../screens/group_detail_screen.dart';
import '../screens/history_screen.dart';
import '../screens/group_list_screen.dart'; // Import ajouté
import '../screens/members_screen.dart';
import '../screens/reports_screen.dart';

// Imports des widgets
import '../widgets/scaffold_with_navbar.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    initialLocation: '/splash',
    navigatorKey: _rootNavigatorKey,
    routes: [
      // --- ROUTES HORS NAVBAR ---
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // --- STRUCTURE AVEC NAVBAR (StatefulShellRoute) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // BRANCHE 0 : ACCUEIL
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'group_detail',
                    builder: (context, state) {
                      final tontine = state.extra as Tontine?;
                      if (tontine == null) {
                        return const Scaffold(body: Center(child: Text('Erreur : Données manquantes')));
                      }
                      return GroupDetailScreen(tontine: tontine, currentUserId: 1);
                    },
                  ),
                  GoRoute(
                    path: 'create_group',
                    builder: (context, state) {
                      final tontine = state.extra as Tontine?;
                      return CreateGroupScreen(existingGroup: tontine);
                    },
                  ),
                  GoRoute(
                    path: 'reports',
                    builder: (context, state) => const ReportsScreen(),
                  ),
                  GoRoute(
                    path: 'history',
                    builder: (context, state) {
                      final tontine = state.extra as Tontine?;
                      if (tontine == null) {
                        return const Scaffold(body: Center(child: Text('Erreur : Tontine manquante')));
                      }
                      return HistoryScreen(tontine: tontine);
                    },
                  ),
                ],
              ),
            ],
          ),

          // BRANCHE 1 : MES TONTINES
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
                      if (tontine == null) {
                        return const Scaffold(body: Center(child: Text('Erreur : Données manquantes')));
                      }
                      return GroupDetailScreen(tontine: tontine, currentUserId: 1);
                    },
                  ),
                ],
              ),
            ],
          ),

          // BRANCHE 2 : MEMBRES
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/members',
                builder: (context, state) => const MembersScreen(members: []),
              ),
            ],
          ),

          // BRANCHE 3 : HISTORIQUE GLOBAL (CORRIGÉ)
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
                      if (tontine == null) {
                        return const Scaffold(
                          body: Center(child: Text('Erreur : Tontine manquante')),
                        );
                      }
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
  );
}