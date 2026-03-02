import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/habit_repository.dart';

class GetHabitStatsUseCase {
  final HabitRepository repository;
  const GetHabitStatsUseCase(this.repository);

  Future<Either<Failure, Map<String, dynamic>>> call(String habitId) =>
      repository.getHabitStats(habitId);
}
