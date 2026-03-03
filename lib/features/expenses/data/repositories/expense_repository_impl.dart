import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/expense_category_entity.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_remote_datasource.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseRemoteDataSource remoteDataSource;

  ExpenseRepositoryImpl({required this.remoteDataSource});

  String get _userId => Supabase.instance.client.auth.currentUser!.id;

  @override
  Future<Either<Failure, List<ExpenseCategoryEntity>>> getCategories() async {
    try {
      final result = await remoteDataSource.getCategories(_userId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactions({
    required DateTime start,
    required DateTime end,
  }) async {
    try {
      final result = await remoteDataSource.getTransactions(
        userId: _userId,
        start: start,
        end: end,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, TransactionEntity>> addTransaction(
    TransactionEntity tx,
  ) async {
    try {
      final result = await remoteDataSource.addTransaction(tx);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, TransactionEntity>> updateTransaction(
    TransactionEntity tx,
  ) async {
    try {
      final result = await remoteDataSource.updateTransaction(tx);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String id) async {
    try {
      await remoteDataSource.deleteTransaction(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, double>>> getBalance({
    required DateTime start,
    required DateTime end,
  }) async {
    try {
      final result = await remoteDataSource.getBalance(
        userId: _userId,
        start: start,
        end: end,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getCategoryBreakdown({
    required DateTime start,
    required DateTime end,
  }) async {
    try {
      final result = await remoteDataSource.getCategoryBreakdown(
        userId: _userId,
        start: start,
        end: end,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BudgetEntity>>> getBudgets({
    required int month,
    required int year,
  }) async {
    try {
      final result = await remoteDataSource.getBudgets(
        userId: _userId,
        month: month,
        year: year,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getDailyTotals({
    required DateTime start,
    required DateTime end,
  }) async {
    try {
      final result = await remoteDataSource.getDailyTotals(
        userId: _userId,
        start: start,
        end: end,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
