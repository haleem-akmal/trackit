import 'package:equatable/equatable.dart';

/// Expense category entity
class ExpenseCategoryEntity extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String icon;
  final String color;
  final bool isDefault;
  final bool isIncome;
  final int sortOrder;
  final DateTime createdAt;

  const ExpenseCategoryEntity({
    required this.id,
    required this.userId,
    required this.name,
    required this.icon,
    this.color = '#6C63FF',
    this.isDefault = false,
    this.isIncome = false,
    this.sortOrder = 0,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    icon,
    color,
    isDefault,
    isIncome,
    sortOrder,
  ];
}
