import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../core/calendar_date.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/habits/create_habit_page.dart';
import '../features/habits/edit_habit_page.dart';
import '../features/habits/habits_page.dart';
import '../features/journal/journal_editor_page.dart';
import '../features/journal/journal_page.dart';
import '../features/journal/journal_read_page.dart';
import '../features/onboarding/start_page.dart';
import '../features/settings/settings_page.dart';
import '../features/sleep/sleep_editor_page.dart';
import '../features/sleep/sleep_page.dart';
import 'main_shell.dart';

GoRouter createRouter({required String initialLocation}) {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/start', builder: (context, state) => const StartPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          _tab('/dashboard', const DashboardPage(), [
            GoRoute(
              path: 'settings',
              parentNavigatorKey: rootKey,
              builder: (context, state) => const SettingsPage(),
            ),
          ]),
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
          _tab('/journal', const JournalPage(), [
            GoRoute(
              path: 'write/:date',
              parentNavigatorKey: rootKey,
              builder: (context, state) =>
                  JournalEditorPage(date: _date(state)),
            ),
            GoRoute(
              path: ':date',
              parentNavigatorKey: rootKey,
              builder: (context, state) => JournalReadPage(date: _date(state)),
              routes: [
                GoRoute(
                  path: 'edit',
                  parentNavigatorKey: rootKey,
                  builder: (context, state) =>
                      JournalEditorPage(date: _date(state)),
                ),
              ],
            ),
          ]),
          _tab('/sleep', const SleepPage(), [
            GoRoute(
              path: 'write/:date',
              parentNavigatorKey: rootKey,
              builder: (context, state) => SleepEditorPage(date: _date(state)),
            ),
          ]),
        ],
      ),
    ],
  );
}

CalendarDate _date(GoRouterState state) =>
    CalendarDate.parse(state.pathParameters['date']!);

StatefulShellBranch _tab(
  String path,
  Widget page, [
  List<RouteBase> routes = const [],
]) => StatefulShellBranch(
  routes: [
    GoRoute(path: path, builder: (context, state) => page, routes: routes),
  ],
);
