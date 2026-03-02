import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/transaction_entity.dart';
import '../repositories/expense_repository.dart';

class AddTransactionUseCase {
  final ExpenseRepository repository;
  AddTransactionUseCase(this.repository);

  Future<Either<Failure, TransactionEntity>> call(TransactionEntity tx) =>
      repository.addTransaction(tx);
}
