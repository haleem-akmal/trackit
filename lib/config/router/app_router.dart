import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/expenses/presentation/screens/expenses_screen.dart';
import '../../features/fitness/presentation/screens/fitness_screen.dart';
import '../../features/goals/presentation/screens/goals_screen.dart';
import '../../features/habits/presentation/screens/habits_screen.dart';
import '../../features/mood/presentation/screens/mood_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/reading/presentation/screens/reading_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/sleep/presentation/screens/sleep_screen.dart';
import '../../features/study/presentation/screens/study_screen.dart';
import '../../features/todo/presentation/screens/todo_screen.dart';
import '../../features/water/presentation/screens/water_screen.dart';
import '../shell/shell_screen.dart';

/// App router using GoRouter
class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      // ─── Splash ────────────────────────────────
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),

      // ─── Onboarding ────────────────────────────
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // ─── Auth ──────────────────────────────────
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

      // ─── Shell (Bottom Navigation) ─────────────
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => ShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: '/habits',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HabitListScreen()),
          ),
          GoRoute(
            path: '/expenses',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ExpensesScreen()),
          ),
          GoRoute(
            path: '/todo',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TodoScreen()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsScreen()),
          ),
        ],
      ),

      // ─── Feature Screens ───────────────────────
      GoRoute(path: '/study', builder: (context, state) => const StudyScreen()),
      GoRoute(path: '/water', builder: (context, state) => const WaterScreen()),
      GoRoute(path: '/mood', builder: (context, state) => const MoodScreen()),
      GoRoute(path: '/sleep', builder: (context, state) => const SleepScreen()),
      GoRoute(
        path: '/fitness',
        builder: (context, state) => const FitnessScreen(),
      ),
      GoRoute(
        path: '/reading',
        builder: (context, state) => const ReadingScreen(),
      ),
      GoRoute(path: '/goals', builder: (context, state) => const GoalsScreen()),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
  );
}
