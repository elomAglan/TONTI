import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/splash_screen.dart';
import '../screens/welcome_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/create_group_screen.dart';
import '../screens/group_detail_screen.dart';
import '../screens/history_screen.dart';
import '../models/group.dart';
import '../widgets/scaffold_with_navbar.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    initialLocation: '/splash',
    navigatorKey: _rootNavigatorKey,
    routes: [
      // ---------------------------------------------------------
      // PAGES SANS BARRE DE NAVIGATION (TOP LEVEL)
      // ---------------------------------------------------------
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

      // ---------------------------------------------------------
      // PAGES AVEC BARRE DE NAVIGATION (SHELL ROUTE)
      // ---------------------------------------------------------
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          // Ce widget contient ta barre de navigation et le bouton flottant (+)
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // BRANCHE 1 : ACCUEIL
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'group_detail',
                    builder: (context, state) {
                      final group = state.extra as Group?;
                      if (group == null) {
                        return const Scaffold(body: Center(child: Text('Erreur Groupe')));
                      }
                      return GroupDetailScreen(group: group);
                    },
                  ),
                  GoRoute(
                    path: 'create_group',
                    builder: (context, state) => const CreateGroupScreen(),
                  ),
                ],
              ),
            ],
          ),

          // BRANCHE 2 : GROUPES (Nouveau)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/groups',
                builder: (context, state) => const Scaffold(
                  body: Center(child: Text("Liste des Groupes (À venir)")),
                ),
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