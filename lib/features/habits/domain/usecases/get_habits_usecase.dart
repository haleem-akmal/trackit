import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/habit_entity.dart';
import '../repositories/habit_repository.dart';

class GetHabitsUseCase {
  final HabitRepository repository;
  const GetHabitsUseCase(this.repository);
  Future<Either<Failure, List<HabitEntity>>> call() => repository.getHabits();
}
