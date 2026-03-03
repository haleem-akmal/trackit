import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/expense_category_entity.dart';
import '../entities/transaction_entity.dart';
import '../entities/budget_entity.dart';

abstract class ExpenseRepository {
  Future<Either<Failure, List<ExpenseCategoryEntity>>> getCategories();

  Future<Either<Failure, List<TransactionEntity>>> getTransactions({
    required DateTime start,
    required DateTime end,
  });

  Future<Either<Failure, TransactionEntity>> addTransaction(
    TransactionEntity tx,
  );

  Future<Either<Failure, TransactionEntity>> updateTransaction(
    TransactionEntity tx,
  );

  Future<Either<Failure, void>> deleteTransaction(String id);

  Future<Either<Failure, Map<String, double>>> getBalance({
    required DateTime start,
    required DateTime end,
  });

  Future<Either<Failure, List<Map<String, dynamic>>>> getCategoryBreakdown({
    required DateTime start,
    required DateTime end,
  });

  Future<Either<Failure, List<BudgetEntity>>> getBudgets({
    required int month,
    required int year,
  });

  Future<Either<Failure, List<Map<String, dynamic>>>> getDailyTotals({
    required DateTime start,
    required DateTime end,
  });
}
