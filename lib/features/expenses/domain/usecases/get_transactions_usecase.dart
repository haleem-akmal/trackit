import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/transaction_entity.dart';
import '../repositories/expense_repository.dart';

class GetTransactionsUseCase {
  final ExpenseRepository repository;
  GetTransactionsUseCase(this.repository);

  Future<Either<Failure, List<TransactionEntity>>> call({
    required DateTime start,
    required DateTime end,
  }) => repository.getTransactions(start: start, end: end);
}
