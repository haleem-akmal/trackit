import 'package:equatable/equatable.dart';

import '../../domain/entities/transaction_entity.dart';

abstract class ExpenseEvent extends Equatable {
  const ExpenseEvent();
  @override
  List<Object?> get props => [];
}

class LoadExpenses extends ExpenseEvent {
  final DateTime start;
  final DateTime end;
  const LoadExpenses({required this.start, required this.end});
  @override
  List<Object?> get props => [start, end];
}

class LoadCategories extends ExpenseEvent {
  const LoadCategories();
}

class AddTransaction extends ExpenseEvent {
  final TransactionEntity transaction;
  const AddTransaction(this.transaction);
  @override
  List<Object?> get props => [transaction];
}

class UpdateTransaction extends ExpenseEvent {
  final TransactionEntity transaction;
  const UpdateTransaction(this.transaction);
  @override
  List<Object?> get props => [transaction];
}

class DeleteTransaction extends ExpenseEvent {
  final String id;
  const DeleteTransaction(this.id);
  @override
  List<Object?> get props => [id];
}

class LoadAnalytics extends ExpenseEvent {
  final DateTime start;
  final DateTime end;
  final int month;
  final int year;
  const LoadAnalytics({
    required this.start,
    required this.end,
    required this.month,
    required this.year,
  });
  @override
  List<Object?> get props => [start, end, month, year];
}

class ChangeTimeframe extends ExpenseEvent {
  final String timeframe; // 'daily', 'weekly', 'monthly'
  const ChangeTimeframe(this.timeframe);
  @override
  List<Object?> get props => [timeframe];
}
