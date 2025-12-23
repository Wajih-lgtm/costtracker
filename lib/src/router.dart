import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/main.dart';
import 'package:myapp/src/features/auth/presentation/screens/login_screen.dart';
import 'package:myapp/src/features/auth/presentation/screens/logout_screen.dart';
import 'package:myapp/src/features/auth/presentation/screens/session_expired_screen.dart';
import 'package:myapp/src/features/incidents/presentation/screens/create_incident_screen.dart';
import 'package:myapp/src/features/incidents/presentation/screens/incident_details_screen.dart';
import 'package:myapp/src/features/incidents/presentation/screens/incidents_list_screen.dart';
import 'package:myapp/src/features/master_data/presentation/screens/master_data_screen.dart';
import 'package:myapp/src/features/master_data/presentation/screens/projects_screen.dart';
import 'package:myapp/src/features/master_data/presentation/screens/sites_screen.dart';
import 'package:myapp/src/features/master_data/presentation/screens/wbs_items_screen.dart';
import 'package:myapp/src/presentation/screens/sync_status_screen.dart';
import 'package:myapp/src/screens/home_screen.dart';

final router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/logout', builder: (context, state) => const LogoutScreen()),
    GoRoute(
      path: '/session-expired',
      builder: (context, state) => const SessionExpiredScreen(),
    ),
    GoRoute(
      path: '/sync-status',
      builder: (context, state) => const SyncStatusScreen(),
    ),
    GoRoute(
        path: '/incidents',
        builder: (context, state) => const IncidentsListScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const CreateIncidentScreen(),
            redirect: (context, state) {
              final authService = ProviderScope.containerOf(context).read(authServiceProvider.notifier);
              final role = authService.userRole;
              if (role != 'admin') {
                return '/';
              }
              return null;
            },
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return IncidentDetailsScreen(incidentId: id);
            },
          ),
        ]),
    GoRoute(
      path: '/master-data',
      builder: (context, state) => const MasterDataScreen(),
    ),
    GoRoute(
      path: '/projects',
      builder: (context, state) => const ProjectsScreen(),
    ),
    GoRoute(
      path: '/sites',
      builder: (context, state) => const SitesScreen(),
    ),
    GoRoute(
      path: '/wbs-items',
      builder: (context, state) => const WbsItemsScreen(),
    ),
  ],
  redirect: (context, state) {
    final authService = ProviderScope.containerOf(context).read(authServiceProvider.notifier);
    final isLoggedIn = authService.isLoggedIn;
    final isLoggingIn = state.matchedLocation == '/login';

    if (!isLoggedIn && !isLoggingIn) {
      return '/login';
    }

    if (isLoggedIn && isLoggingIn) {
      return '/';
    }

    return null;
  },
);
