import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/habit_repository.dart';

class DeleteHabitUseCase {
  final HabitRepository repository;
  const DeleteHabitUseCase(this.repository);
  Future<Either<Failure, void>> call(String habitId) =>
      repository.deleteHabit(habitId);
}
