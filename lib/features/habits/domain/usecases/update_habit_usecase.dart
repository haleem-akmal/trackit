import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/habit_entity.dart';
import '../repositories/habit_repository.dart';

class UpdateHabitUseCase {
  final HabitRepository repository;
  const UpdateHabitUseCase(this.repository);
  Future<Either<Failure, HabitEntity>> call(HabitEntity habit) =>
      repository.updateHabit(habit);
}
