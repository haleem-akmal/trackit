import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/habit_entity.dart';
import '../entities/habit_log_entity.dart';

/// Abstract habit repository contract
abstract class HabitRepository {
  Future<Either<Failure, List<HabitEntity>>> getHabits();
  Future<Either<Failure, HabitEntity>> addHabit(HabitEntity habit);
  Future<Either<Failure, HabitEntity>> updateHabit(HabitEntity habit);
  Future<Either<Failure, void>> deleteHabit(String habitId);
  Future<Either<Failure, HabitLogEntity>> toggleHabitLog({
    required String habitId,
    required DateTime date,
    required bool isCompleted,
  });
  Future<Either<Failure, void>> updateHabitLogNote({
    required String habitId,
    required DateTime date,
    required String note,
  });
  Future<Either<Failure, List<HabitLogEntity>>> getHabitLogs(String habitId);
  Future<Either<Failure, List<HabitLogEntity>>> getHabitLogsByRange({
    required String habitId,
    required DateTime start,
    required DateTime end,
  });
  Future<Either<Failure, List<HabitLogEntity>>> getLogsByDate(DateTime date);
  Future<Either<Failure, Map<String, dynamic>>> getHabitStats(String habitId);
}
