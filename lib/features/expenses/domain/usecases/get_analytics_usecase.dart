import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/expense_repository.dart';

class GetAnalyticsUseCase {
  final ExpenseRepository repository;
  GetAnalyticsUseCase(this.repository);

  Future<Either<Failure, Map<String, dynamic>>> call({
    required DateTime start,
    required DateTime end,
    required int month,
    required int year,
  }) async {
    final results = await Future.wait([
      repository.getCategoryBreakdown(start: start, end: end),
      repository.getDailyTotals(start: start, end: end),
      repository.getBudgets(month: month, year: year),
      repository.getBalance(start: start, end: end),
    ]);

    final categoryResult =
        results[0] as Either<Failure, List<Map<String, dynamic>>>;
    final dailyResult =
        results[1] as Either<Failure, List<Map<String, dynamic>>>;
    final budgetResult = results[2];
    final balanceResult = results[3] as Either<Failure, Map<String, double>>;

    // If any fails, return that failure
    if (categoryResult.isLeft()) {
      return Left(categoryResult.fold((l) => l, (_) => const ServerFailure()));
    }
    if (dailyResult.isLeft()) {
      return Left(dailyResult.fold((l) => l, (_) => const ServerFailure()));
    }
    if (budgetResult.isLeft()) {
      return Left(
        (budgetResult as Either<Failure, dynamic>).fold(
          (l) => l,
          (_) => const ServerFailure(),
        ),
      );
    }
    if (balanceResult.isLeft()) {
      return Left(balanceResult.fold((l) => l, (_) => const ServerFailure()));
    }

    return Right({
      'categories': categoryResult.getOrElse(() => []),
      'dailyTotals': dailyResult.getOrElse(() => []),
      'budgets': budgetResult.fold((_) => [], (r) => r),
      'balance': balanceResult.getOrElse(() => {}),
    });
  }
}
