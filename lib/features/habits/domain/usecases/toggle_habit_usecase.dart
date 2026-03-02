import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/habit_log_entity.dart';
import '../repositories/habit_repository.dart';

class ToggleHabitUseCase {
  final HabitRepository repository;
  const ToggleHabitUseCase(this.repository);

  Future<Either<Failure, HabitLogEntity>> call({
    required String habitId,
    required DateTime date,
    required bool isCompleted,
  }) => repository.toggleHabitLog(
    habitId: habitId,
    date: date,
    isCompleted: isCompleted,
  );
}
