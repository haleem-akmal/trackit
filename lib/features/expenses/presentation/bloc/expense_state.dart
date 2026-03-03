import 'package:equatable/equatable.dart';

import '../../domain/entities/expense_category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/budget_entity.dart';

abstract class ExpenseState extends Equatable {
  const ExpenseState();
  @override
  List<Object?> get props => [];
}

class ExpenseInitial extends ExpenseState {
  const ExpenseInitial();
}

class ExpenseLoading extends ExpenseState {
  const ExpenseLoading();
}

class ExpenseLoaded extends ExpenseState {
  final List<TransactionEntity> transactions;
  final List<ExpenseCategoryEntity> categories;
  final Map<String, double> balance; // {income, expense, balance}
  final String timeframe;
  final DateTime rangeStart;
  final DateTime rangeEnd;

  const ExpenseLoaded({
    required this.transactions,
    required this.categories,
    required this.balance,
    this.timeframe = 'daily',
    required this.rangeStart,
    required this.rangeEnd,
  });

  @override
  List<Object?> get props => [
    transactions,
    categories,
    balance,
    timeframe,
    rangeStart,
    rangeEnd,
  ];

  ExpenseLoaded copyWith({
    List<TransactionEntity>? transactions,
    List<ExpenseCategoryEntity>? categories,
    Map<String, double>? balance,
    String? timeframe,
    DateTime? rangeStart,
    DateTime? rangeEnd,
  }) {
    return ExpenseLoaded(
      transactions: transactions ?? this.transactions,
      categories: categories ?? this.categories,
      balance: balance ?? this.balance,
      timeframe: timeframe ?? this.timeframe,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
    );
  }
}

class ExpenseAnalyticsLoaded extends ExpenseState {
  final List<Map<String, dynamic>> categoryBreakdown;
  final List<Map<String, dynamic>> dailyTotals;
  final List<BudgetEntity> budgets;
  final Map<String, double> balance;
  final DateTime rangeStart;
  final DateTime rangeEnd;

  const ExpenseAnalyticsLoaded({
    required this.categoryBreakdown,
    required this.dailyTotals,
    required this.budgets,
    required this.balance,
    required this.rangeStart,
    required this.rangeEnd,
  });

  @override
  List<Object?> get props => [
    categoryBreakdown,
    dailyTotals,
    budgets,
    balance,
    rangeStart,
    rangeEnd,
  ];
}

class TransactionAdded extends ExpenseState {
  final TransactionEntity transaction;
  const TransactionAdded(this.transaction);
  @override
  List<Object?> get props => [transaction];
}

class CategoriesLoaded extends ExpenseState {
  final List<ExpenseCategoryEntity> categories;
  const CategoriesLoaded(this.categories);
  @override
  List<Object?> get props => [categories];
}

class ExpenseError extends ExpenseState {
  final String message;
  const ExpenseError(this.message);
  @override
  List<Object?> get props => [message];
}
