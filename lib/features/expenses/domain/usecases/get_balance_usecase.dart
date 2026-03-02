import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/expense_repository.dart';

class GetBalanceUseCase {
  final ExpenseRepository repository;
  GetBalanceUseCase(this.repository);

  Future<Either<Failure, Map<String, double>>> call({
    required DateTime start,
    required DateTime end,
  }) => repository.getBalance(start: start, end: end);
}
