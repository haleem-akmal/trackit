import 'package:equatable/equatable.dart';

/// Budget entity
class BudgetEntity extends Equatable {
  final String id;
  final String userId;
  final String? categoryId;
  final double amount;
  final int month;
  final int year;
  final int alertPercentage;
  final bool alertSent;
  final DateTime createdAt;

  // Joined / computed
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final double spent;

  const BudgetEntity({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.amount,
    required this.month,
    required this.year,
    this.alertPercentage = 80,
    this.alertSent = false,
    required this.createdAt,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.spent = 0,
  });

  double get progress => amount > 0 ? (spent / amount).clamp(0.0, 1.5) : 0;
  bool get isOverBudget => spent > amount;
  bool get isWarning => progress >= (alertPercentage / 100);

  @override
  List<Object?> get props => [id, userId, categoryId, amount, month, year];
}
