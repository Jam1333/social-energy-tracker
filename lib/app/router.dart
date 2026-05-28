import 'package:go_router/go_router.dart';

import '../features/dashboard/presentation/dashboard_shell.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/interactions/presentation/log_interaction_screen.dart';
import '../features/insights/presentation/insights_screen.dart';
import '../features/people/presentation/person_detail_screen.dart';
import '../features/people/presentation/people_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return DashboardShell(
            location: state.uri.toString(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/people',
            name: 'people',
            builder: (context, state) => const PeopleScreen(),
          ),
          GoRoute(
            path: '/insights',
            name: 'insights',
            builder: (context, state) => const InsightsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/log',
        name: 'log',
        builder: (context, state) => const LogInteractionScreen(),
      ),
      GoRoute(
        path: '/person/:id',
        name: 'person-detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PersonDetailScreen(personId: id);
        },
      ),
    ],
  );
}
