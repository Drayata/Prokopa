import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/tab_page.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/habits/create_habit_page.dart';
import '../features/habits/edit_habit_page.dart';
import '../features/habits/habits_page.dart';
import 'main_shell.dart';

GoRouter createRouter() {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/dashboard',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          _tab('/dashboard', const DashboardPage()),
          _tab('/habits', const HabitsPage(), [
            GoRoute(
              path: 'new',
              parentNavigatorKey: rootKey,
              builder: (context, state) => const CreateHabitPage(),
            ),
            GoRoute(
              path: r':id(\d+)',
              parentNavigatorKey: rootKey,
              builder: (context, state) =>
                  EditHabitPage(id: int.parse(state.pathParameters['id']!)),
            ),
          ]),
          _tab('/journal', const TabPage(title: 'Jurnal')),
          _tab('/sleep', const TabPage(title: 'Tidur')),
        ],
      ),
    ],
  );
}

StatefulShellBranch _tab(
  String path,
  Widget page, [
  List<RouteBase> routes = const [],
]) => StatefulShellBranch(
  routes: [
    GoRoute(path: path, builder: (context, state) => page, routes: routes),
  ],
);
