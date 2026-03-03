import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/budget_entity.dart';

import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/add_transaction_usecase.dart';
import '../../domain/usecases/get_transactions_usecase.dart';
import '../../domain/usecases/get_balance_usecase.dart';
import '../../domain/usecases/get_analytics_usecase.dart';
import 'expense_event.dart';
import 'expense_state.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  final GetTransactionsUseCase getTransactions;
  final AddTransactionUseCase addTransaction;
  final GetBalanceUseCase getBalance;
  final GetAnalyticsUseCase getAnalytics;
  final ExpenseRepository repository;

  ExpenseBloc({
    required this.getTransactions,
    required this.addTransaction,
    required this.getBalance,
    required this.getAnalytics,
    required this.repository,
  }) : super(const ExpenseInitial()) {
    on<LoadExpenses>(_onLoadExpenses);
    on<LoadCategories>(_onLoadCategories);
    on<AddTransaction>(_onAddTransaction);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
    on<LoadAnalytics>(_onLoadAnalytics);
    on<ChangeTimeframe>(_onChangeTimeframe);
  }

  Future<void> _onLoadExpenses(
    LoadExpenses event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseLoading());

    final txResult = await getTransactions(start: event.start, end: event.end);
    final balResult = await getBalance(start: event.start, end: event.end);
    final catResult = await repository.getCategories();

    final txFailed = txResult.isLeft();
    final balFailed = balResult.isLeft();

    if (txFailed || balFailed) {
      emit(
        ExpenseError(
          txResult.fold((l) => l.message, (_) => '') +
              balResult.fold((l) => l.message, (_) => ''),
        ),
      );
      return;
    }

    emit(
      ExpenseLoaded(
        transactions: txResult.getOrElse(() => []),
        balance: balResult.getOrElse(
          () => {'income': 0.0, 'expense': 0.0, 'balance': 0.0},
        ),
        categories: catResult.getOrElse(() => []),
        rangeStart: event.start,
        rangeEnd: event.end,
      ),
    );
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<ExpenseState> emit,
  ) async {
    final result = await repository.getCategories();
    result.fold((failure) => emit(ExpenseError(failure.message)), (categories) {
      if (state is ExpenseLoaded) {
        final current = state as ExpenseLoaded;
        emit(current.copyWith(categories: categories));
      } else {
        emit(CategoriesLoaded(categories));
      }
    });
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<ExpenseState> emit,
  ) async {
    final previousState = state;
    final result = await addTransaction(event.transaction);
    result.fold((failure) => emit(ExpenseError(failure.message)), (tx) {
      emit(TransactionAdded(tx));
      if (previousState is ExpenseLoaded) {
        add(
          LoadExpenses(
            start: previousState.rangeStart,
            end: previousState.rangeEnd,
          ),
        );
      } else {
        add(const ChangeTimeframe('daily'));
      }
    });
  }

  Future<void> _onUpdateTransaction(
    UpdateTransaction event,
    Emitter<ExpenseState> emit,
  ) async {
    final previousState = state;
    final result = await repository.updateTransaction(event.transaction);
    result.fold((failure) => emit(ExpenseError(failure.message)), (tx) {
      emit(TransactionAdded(tx)); // Reuse to pop screen in UI
      if (previousState is ExpenseLoaded) {
        add(
          LoadExpenses(
            start: previousState.rangeStart,
            end: previousState.rangeEnd,
          ),
        );
      } else {
        add(const ChangeTimeframe('daily'));
      }
    });
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<ExpenseState> emit,
  ) async {
    final previousState = state;

    // Optimistic Update
    if (previousState is ExpenseLoaded) {
      try {
        final txToDelete = previousState.transactions.firstWhere(
          (tx) => tx.id == event.id,
        );
        final newTransactions = previousState.transactions
            .where((tx) => tx.id != event.id)
            .toList();

        final amt = txToDelete.amount;
        final isIncome = txToDelete.type == 'income';

        final currentBalance = Map<String, double>.from(previousState.balance);
        if (isIncome) {
          currentBalance['income'] = (currentBalance['income'] ?? 0) - amt;
        } else {
          currentBalance['expense'] = (currentBalance['expense'] ?? 0) - amt;
        }
        currentBalance['balance'] =
            (currentBalance['income'] ?? 0) - (currentBalance['expense'] ?? 0);

        emit(
          previousState.copyWith(
            transactions: newTransactions,
            balance: currentBalance,
          ),
        );
      } catch (_) {
        // Ignore if item wasn't in list
      }
    }

    // Actual Request
    final result = await repository.deleteTransaction(event.id);
    result.fold((failure) {
      emit(ExpenseError(failure.message));
      if (previousState is ExpenseLoaded) {
        emit(previousState); // Revert
      }
    }, (_) {});
  }

  Future<void> _onLoadAnalytics(
    LoadAnalytics event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseLoading());
    final result = await getAnalytics(
      start: event.start,
      end: event.end,
      month: event.month,
      year: event.year,
    );
    result.fold(
      (failure) => emit(ExpenseError(failure.message)),
      (data) => emit(
        ExpenseAnalyticsLoaded(
          categoryBreakdown: data['categories'] as List<Map<String, dynamic>>,
          dailyTotals: data['dailyTotals'] as List<Map<String, dynamic>>,
          budgets: (data['budgets'] as List).cast<BudgetEntity>(),
          balance: data['balance'] as Map<String, double>,
          rangeStart: event.start,
          rangeEnd: event.end,
        ),
      ),
    );
  }

  Future<void> _onChangeTimeframe(
    ChangeTimeframe event,
    Emitter<ExpenseState> emit,
  ) async {
    final now = DateTime.now();
    late DateTime start;
    late DateTime end;

    switch (event.timeframe) {
      case 'daily':
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
        break;
      case 'weekly':
        final weekday = now.weekday;
        start = DateTime(now.year, now.month, now.day - weekday + 1);
        end = start.add(const Duration(days: 7));
        break;
      case 'monthly':
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 0);
        break;
      default:
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
    }

    add(LoadExpenses(start: start, end: end));
  }
}
