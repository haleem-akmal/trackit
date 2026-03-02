import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/routes/app_router.dart';
import 'config/themes/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'features/habits/presentation/bloc/habit_bloc.dart';
import 'features/expenses/presentation/bloc/expense_bloc.dart';
import 'features/onboarding/presentation/bloc/tracker_config_bloc.dart';
import 'injection_container.dart';

/// Root application widget
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthBloc>()),
        BlocProvider(
          create: (_) =>
              sl<TrackerConfigBloc>()..add(const LoadTrackerConfig()),
        ),
        BlocProvider(create: (_) => sl<DashboardBloc>()),
        BlocProvider(create: (_) => sl<HabitBloc>()),
        BlocProvider(create: (_) => sl<ExpenseBloc>()),
      ],
      child: MaterialApp.router(
        title: 'TrackIt',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
