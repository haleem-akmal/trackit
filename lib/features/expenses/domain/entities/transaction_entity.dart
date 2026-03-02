import 'package:equatable/equatable.dart';

/// Transaction entity
class TransactionEntity extends Equatable {
  final String id;
  final String userId;
  final String? categoryId;
  final String title;
  final double amount;
  final String type; // 'income' | 'expense'
  final String paymentMode;
  final DateTime transactionDate;
  final String? transactionTime;
  final String? note;
  final String? receiptUrl;
  final bool isRecurring;
  final String? recurringType;
  final DateTime createdAt;

  // Joined fields (not in DB, populated from join)
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;

  const TransactionEntity({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.title,
    required this.amount,
    required this.type,
    this.paymentMode = 'cash',
    required this.transactionDate,
    this.transactionTime,
    this.note,
    this.receiptUrl,
    this.isRecurring = false,
    this.recurringType,
    required this.createdAt,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });

  bool get isExpense => type == 'expense';
  bool get isIncome => type == 'income';

  @override
  List<Object?> get props => [id, userId, title, amount, type, transactionDate];
}
