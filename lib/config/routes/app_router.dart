import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/expenses/presentation/screens/expenses_screen.dart';
import '../../features/expenses/presentation/screens/add_expense_screen.dart';
import '../../features/expenses/presentation/screens/expense_analytics_screen.dart';
import '../../features/fitness/presentation/screens/fitness_screen.dart';
import '../../features/goals/presentation/screens/goals_screen.dart';
import '../../features/habits/presentation/screens/habits_add_screen.dart';
import '../../features/habits/presentation/screens/habit_detail_screen.dart';
import '../../features/habits/presentation/screens/habits_screen.dart';
// HabitsScreen exports HabitListScreen, HabitsAddScreen exports AddHabitScreen
import '../../features/mood/presentation/screens/mood_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/select_trackers_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/reading/presentation/screens/reading_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/shell/presentation/screens/main_shell.dart';
import '../../features/sleep/presentation/screens/sleep_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/study/presentation/screens/study_screen.dart';
import '../../features/todo/presentation/screens/todo_screen.dart';
import '../../features/water/presentation/screens/water_screen.dart';
import 'route_names.dart';

/// App router using GoRouter — all routes with auth redirect
class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  /// Auth-aware redirect logic
  static String? _authRedirect(BuildContext context, GoRouterState state) {
    final session = Supabase.instance.client.auth.currentSession;
    final isLoggedIn = session != null;
    final location = state.uri.path;

    // Allow splash and onboarding without redirect
    if (location == RouteNames.splashPath ||
        location == RouteNames.onboardingPath) {
      return null;
    }

    // Auth pages — if already logged in, go home
    final isAuthRoute = location.startsWith('/auth');
    if (isAuthRoute && isLoggedIn) {
      return RouteNames.homePath;
    }

    // Select trackers — require auth
    if (location == '/select-trackers' && !isLoggedIn) {
      return RouteNames.loginPath;
    }

    // Protected pages — if not logged in, go to login
    if (!isAuthRoute && !isLoggedIn) {
      return RouteNames.loginPath;
    }

    return null;
  }

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.splashPath,
    debugLogDiagnostics: true,
    redirect: _authRedirect,
    routes: [
      // ─── Splash ────────────────────────────────
      GoRoute(
        path: RouteNames.splashPath,
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // ─── Onboarding ────────────────────────────
      GoRoute(
        path: RouteNames.onboardingPath,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // ─── Select Trackers ──────────────────────
      GoRoute(
        path: '/select-trackers',
        name: 'select-trackers',
        builder: (context, state) => const SelectTrackersScreen(),
      ),

      // ─── Auth ──────────────────────────────────
      GoRoute(
        path: RouteNames.loginPath,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.registerPath,
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // ─── Shell (Bottom Navigation) ─────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.homePath,
                name: RouteNames.home,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: DashboardScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.analyticsPath,
                name: RouteNames.analytics,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: AnalyticsScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.calendarPath,
                name: RouteNames.calendar,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: CalendarScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.settingsPath,
                name: RouteNames.settings,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SettingsScreen()),
              ),
            ],
          ),
        ],
      ),

      // ─── Trackers ──────────────────────────────
      GoRoute(
        path: RouteNames.habitsPath,
        name: RouteNames.habits,
        builder: (context, state) => const HabitListScreen(),
      ),
      GoRoute(
        path: RouteNames.addHabitPath,
        name: RouteNames.addHabit,
        builder: (context, state) {
          final habit = state.extra as dynamic;
          return AddHabitScreen(habitToEdit: habit);
        },
      ),
      GoRoute(
        path: '${RouteNames.habitsPath}/:id',
        name: RouteNames.habitDetail,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return HabitDetailScreen(habitId: id);
        },
      ),
      GoRoute(
        path: RouteNames.expensesPath,
        name: RouteNames.expenses,
        builder: (context, state) => const ExpensesScreen(),
      ),
      GoRoute(
        path: RouteNames.addExpensePath,
        name: RouteNames.addExpense,
        builder: (context, state) {
          final tx =
              state.extra
                  as dynamic; // Cast as dynamic to avoid import issues here, will cast in screen
          return AddExpenseScreen(transactionToEdit: tx);
        },
      ),
      GoRoute(
        path: RouteNames.analyticsExpensePath,
        name: RouteNames.analyticsExpense,
        builder: (context, state) => const ExpenseAnalyticsScreen(),
      ),
      GoRoute(
        path: RouteNames.tasksPath,
        name: RouteNames.tasks,
        builder: (context, state) => const TodoScreen(),
      ),
      GoRoute(
        path: RouteNames.studyPath,
        name: RouteNames.study,
        builder: (context, state) => const StudyScreen(),
      ),
      GoRoute(
        path: RouteNames.waterPath,
        name: RouteNames.water,
        builder: (context, state) => const WaterScreen(),
      ),
      GoRoute(
        path: RouteNames.moodPath,
        name: RouteNames.mood,
        builder: (context, state) => const MoodScreen(),
      ),
      GoRoute(
        path: RouteNames.sleepPath,
        name: RouteNames.sleep,
        builder: (context, state) => const SleepScreen(),
      ),
      GoRoute(
        path: RouteNames.fitnessPath,
        name: RouteNames.fitness,
        builder: (context, state) => const FitnessScreen(),
      ),
      GoRoute(
        path: RouteNames.readingPath,
        name: RouteNames.reading,
        builder: (context, state) => const ReadingScreen(),
      ),
      GoRoute(
        path: RouteNames.goalsPath,
        name: RouteNames.goals,
        builder: (context, state) => const GoalsScreen(),
      ),
      GoRoute(
        path: RouteNames.profilePath,
        name: RouteNames.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
}
