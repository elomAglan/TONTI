import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Import des écrans
import '../screens/splash_screen.dart';
import '../screens/welcome_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/groups_screen.dart';
import '../screens/create_group_screen.dart';
import '../screens/group_detail_screen.dart';
import '../screens/history_screen.dart';
import '../screens/members_screen.dart';
import '../screens/reports_screen.dart';

// Import du modèle corrigé
import '../models/tontine.dart';
import '../widgets/scaffold_with_navbar.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    initialLocation: '/splash',
    navigatorKey: _rootNavigatorKey,
    routes: [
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

      // --- STRUCTURE AVEC NAVBAR (ShellRoute) ---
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
                      // Correction : Utilisation du modèle Tontine et paramètre tontine
                      final tontine = state.extra as Tontine?;
                      return tontine != null
                          ? GroupDetailScreen(tontine: tontine)
                          : const Scaffold(
                              body: Center(child: Text('Tontine introuvable')),
                            );
                    },
                  ),
                  GoRoute(
                    path: 'create_group',
                    builder: (context, state) {
                      // On passe l'objet tontine existant si on veut redémarrer un cycle
                      final tontine = state.extra as Tontine?;
                      return CreateGroupScreen(existingGroup: tontine);
                    },
                  ),
                  GoRoute(
                    path: 'reports',
                    builder: (context, state) => const ReportsScreen(),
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

          // BRANCHE 3 : HISTORIQUE
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}