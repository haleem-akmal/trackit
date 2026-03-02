import '../../domain/entities/expense_category_entity.dart';

class ExpenseCategoryModel extends ExpenseCategoryEntity {
  const ExpenseCategoryModel({
    required super.id,
    required super.userId,
    required super.name,
    required super.icon,
    super.color,
    super.isDefault,
    super.isIncome,
    super.sortOrder,
    required super.createdAt,
  });

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? '',
      name: json['name'] as String,
      icon: json['icon'] as String,
      color: json['color'] as String? ?? '#6C63FF',
      isDefault: json['is_default'] as bool? ?? false,
      isIncome: json['is_income'] as bool? ?? false,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'name': name,
    'icon': icon,
    'color': color,
    'is_default': isDefault,
    'is_income': isIncome,
    'sort_order': sortOrder,
  };
}
