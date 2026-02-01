import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
import '../models/group.dart';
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

      // --- PAGES AVEC NAVBAR (4 BRANCHES RÉELLES) ---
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
                      final group = state.extra as Group?;
                      return group != null
                        ? GroupDetailScreen(group: group)
                        : const Scaffold(body: Center(child: Text('Groupe introuvable')));
                    },
                  ),
                  GoRoute(
                    path: 'create_group',
                    builder: (context, state) {
                      final existingGroup = state.extra as Group?;
                      return CreateGroupScreen(existingGroup: existingGroup);
                    },
                  ),
                  // PERFORMANCE EST ICI MAINTENANT (Sous-route de Home)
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