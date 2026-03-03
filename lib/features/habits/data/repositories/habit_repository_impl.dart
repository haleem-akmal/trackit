import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/habit_local_datasource.dart';
import '../datasources/habit_remote_datasource.dart';

/// Offline-first habit repository:
/// 1. Return cached data immediately for instant UI
/// 2. Fetch fresh data from Supabase in background
/// 3. Queue toggle operations if offline
class HabitRepositoryImpl implements HabitRepository {
  final HabitRemoteDataSource remoteDataSource;
  final HabitLocalDataSource localDataSource;

  HabitRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  String get _userId => Supabase.instance.client.auth.currentUser!.id;

  @override
  Future<Either<Failure, List<HabitEntity>>> getHabits() async {
    try {
      // Try remote first
      final habits = await remoteDataSource.getHabits(_userId);
      // Cache for offline
      await localDataSource.cacheHabits(habits);
      return Right(habits);
    } catch (e) {
      // Fallback to cache
      try {
        final cached = await localDataSource.getCachedHabits();
        if (cached.isNotEmpty) return Right(cached);
        return Left(ServerFailure(message: e.toString()));
      } catch (_) {
        return Left(ServerFailure(message: e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, HabitEntity>> addHabit(HabitEntity habit) async {
    try {
      final result = await remoteDataSource.addHabit(habit);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, HabitEntity>> updateHabit(HabitEntity habit) async {
    try {
      final result = await remoteDataSource.updateHabit(habit);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteHabit(String habitId) async {
    try {
      await remoteDataSource.deleteHabit(habitId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, HabitLogEntity>> toggleHabitLog({
    required String habitId,
    required DateTime date,
    required bool isCompleted,
  }) async {
    try {
      final result = await remoteDataSource.toggleHabitLog(
        userId: _userId,
        habitId: habitId,
        date: date,
        isCompleted: isCompleted,
      );
      return Right(result);
    } catch (e) {
      // Queue for later sync
      try {
        await localDataSource.cachePendingToggle({
          'habit_id': habitId,
          'date': date.toIso8601String(),
          'is_completed': isCompleted,
        });

        // Return a mock success so the UI doesn't revert
        return Right(
          HabitLogEntity(
            id: 'temp_${habitId}_${date.millisecondsSinceEpoch}',
            userId: _userId,
            habitId: habitId,
            logDate: date,
            isCompleted: isCompleted,
            createdAt: DateTime.now(),
          ),
        );
      } catch (_) {}
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<HabitLogEntity>>> getHabitLogs(
    String habitId,
  ) async {
    try {
      final logs = await remoteDataSource.getHabitLogs(habitId);
      return Right(logs);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<HabitLogEntity>>> getHabitLogsByRange({
    required String habitId,
    required DateTime start,
    required DateTime end,
  }) async {
    try {
      final logs = await remoteDataSource.getHabitLogsByRange(
        habitId: habitId,
        start: start,
        end: end,
      );
      return Right(logs);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<HabitLogEntity>>> getLogsByDate(
    DateTime date,
  ) async {
    try {
      final logs = await remoteDataSource.getLogsByDate(_userId, date);

      final today = DateTime.now();
      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {
        await localDataSource.cacheTodayLogs(logs.toList());
      }
      return Right(logs);
    } catch (e) {
      final today = DateTime.now();
      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {
        try {
          final cached = await localDataSource.getCachedTodayLogs();
          if (cached.isNotEmpty) return Right(cached);
          return Left(ServerFailure(message: e.toString()));
        } catch (_) {
          return Left(ServerFailure(message: e.toString()));
        }
      }
      return const Right([]);
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getHabitStats(
    String habitId,
  ) async {
    try {
      final stats = await remoteDataSource.getHabitStats(_userId, habitId);
      return Right(stats);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateHabitLogNote({
    required String habitId,
    required DateTime date,
    required String note,
  }) async {
    try {
      await remoteDataSource.updateHabitLogNote(
        userId: _userId,
        habitId: habitId,
        date: date,
        note: note,
      );
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
