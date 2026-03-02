import '../../domain/entities/budget_entity.dart';

class BudgetModel extends BudgetEntity {
  const BudgetModel({
    required super.id,
    required super.userId,
    super.categoryId,
    required super.amount,
    required super.month,
    required super.year,
    super.alertPercentage,
    super.alertSent,
    required super.createdAt,
    super.categoryName,
    super.categoryIcon,
    super.categoryColor,
    super.spent,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json, {double spent = 0}) {
    final category = json['expense_categories'] as Map<String, dynamic>?;

    return BudgetModel(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? '',
      categoryId: json['category_id'] as String?,
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      month: json['month'] as int,
      year: json['year'] as int,
      alertPercentage: json['alert_percentage'] as int? ?? 80,
      alertSent: json['alert_sent'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      categoryName: category?['name'] as String?,
      categoryIcon: category?['icon'] as String?,
      categoryColor: category?['color'] as String?,
      spent: spent,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'category_id': categoryId,
    'amount': amount,
    'month': month,
    'year': year,
    'alert_percentage': alertPercentage,
  };
}
