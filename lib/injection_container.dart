import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';

import 'core/services/calendar_service.dart';
import 'core/services/calendar_service_impl.dart';
import 'core/services/network_info.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/google_login_usecase.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/logout_usecase.dart';
import 'features/auth/domain/usecases/register_usecase.dart';
import 'features/auth/domain/usecases/reset_password_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/dashboard/data/datasources/dashboard_datasource.dart';
import 'features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'features/onboarding/data/datasources/tracker_config_datasource.dart';
import 'features/onboarding/data/repositories/tracker_config_repository_impl.dart';
import 'features/onboarding/domain/repositories/tracker_config_repository.dart';
import 'features/onboarding/presentation/bloc/tracker_config_bloc.dart';
import 'features/habits/data/datasources/habit_local_datasource.dart';
import 'features/habits/data/datasources/habit_remote_datasource.dart';
import 'features/habits/data/repositories/habit_repository_impl.dart';
import 'features/habits/domain/repositories/habit_repository.dart';
import 'features/habits/domain/usecases/add_habit_usecase.dart';
import 'features/habits/domain/usecases/delete_habit_usecase.dart';
import 'features/habits/domain/usecases/get_habit_stats_usecase.dart';
import 'features/habits/domain/usecases/get_habits_usecase.dart';
import 'features/habits/domain/usecases/toggle_habit_usecase.dart';
import 'features/habits/domain/usecases/update_habit_usecase.dart';
import 'features/habits/presentation/bloc/habit_bloc.dart';
import 'features/expenses/data/datasources/expense_remote_datasource.dart';
import 'features/expenses/data/repositories/expense_repository_impl.dart';
import 'features/expenses/domain/repositories/expense_repository.dart';
import 'features/expenses/domain/usecases/add_transaction_usecase.dart';
import 'features/expenses/domain/usecases/get_analytics_usecase.dart';
import 'features/expenses/domain/usecases/get_balance_usecase.dart';
import 'features/expenses/domain/usecases/get_transactions_usecase.dart';
import 'features/expenses/presentation/bloc/expense_bloc.dart';

/// Global service locator instance
final sl = GetIt.instance;

/// Initialize all dependencies
Future<void> initializeDependencies() async {
  // ─── Core Services ───────────────────────────
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfo(Connectivity()));
  sl.registerLazySingleton<CalendarService>(() => CalendarServiceImpl());

  // ─── Auth Feature ────────────────────────────

  // BLoC
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      registerUseCase: sl(),
      googleLoginUseCase: sl(),
      logoutUseCase: sl(),
      resetPasswordUseCase: sl(),
      authRepository: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => GoogleLoginUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => ResetPasswordUseCase(sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(),
  );

  // ─── Tracker Config Feature ──────────────────

  // BLoC
  sl.registerFactory(() => TrackerConfigBloc(repository: sl()));

  // Repository
  sl.registerLazySingleton<TrackerConfigRepository>(
    () => TrackerConfigRepositoryImpl(dataSource: sl()),
  );

  // Data Source
  sl.registerLazySingleton<TrackerConfigDataSource>(
    () => TrackerConfigDataSourceImpl(),
  );

  // ─── Dashboard Feature ───────────────────────

  // BLoC
  sl.registerFactory(() => DashboardBloc(repository: sl()));

  // Repository
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(dataSource: sl()),
  );

  // Data Source
  sl.registerLazySingleton(() => DashboardDataSource());

  // ─── Habits Feature ──────────────────────────

  // BLoC
  sl.registerFactory(
    () => HabitBloc(
      getHabits: sl(),
      addHabit: sl(),
      updateHabit: sl(),
      deleteHabit: sl(),
      toggleHabit: sl(),
      getHabitStats: sl(),
      repository: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetHabitsUseCase(sl()));
  sl.registerLazySingleton(() => AddHabitUseCase(sl()));
  sl.registerLazySingleton(() => UpdateHabitUseCase(sl()));
  sl.registerLazySingleton(() => DeleteHabitUseCase(sl()));
  sl.registerLazySingleton(() => ToggleHabitUseCase(sl()));
  sl.registerLazySingleton(() => GetHabitStatsUseCase(sl()));

  // Repository
  sl.registerLazySingleton<HabitRepository>(
    () => HabitRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<HabitRemoteDataSource>(
    () => HabitRemoteDataSourceImpl(),
  );
  sl.registerLazySingleton<HabitLocalDataSource>(
    () => HabitLocalDataSourceImpl(),
  );

  // ─── Expenses Feature ─────────────────────────

  // BLoC
  sl.registerFactory(
    () => ExpenseBloc(
      getTransactions: sl(),
      addTransaction: sl(),
      getBalance: sl(),
      getAnalytics: sl(),
      repository: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetTransactionsUseCase(sl()));
  sl.registerLazySingleton(() => AddTransactionUseCase(sl()));
  sl.registerLazySingleton(() => GetBalanceUseCase(sl()));
  sl.registerLazySingleton(() => GetAnalyticsUseCase(sl()));

  // Repository
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(remoteDataSource: sl()),
  );

  // Data Source
  sl.registerLazySingleton<ExpenseRemoteDataSource>(
    () => ExpenseRemoteDataSourceImpl(),
  );
}
