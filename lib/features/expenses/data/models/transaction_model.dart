import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.userId,
    super.categoryId,
    required super.title,
    required super.amount,
    required super.type,
    super.paymentMode,
    required super.transactionDate,
    super.transactionTime,
    super.note,
    super.receiptUrl,
    super.isRecurring,
    super.recurringType,
    required super.createdAt,
    super.categoryName,
    super.categoryIcon,
    super.categoryColor,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    // Handle joined category data
    final category = json['expense_categories'] as Map<String, dynamic>?;

    return TransactionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? '',
      categoryId: json['category_id'] as String?,
      title: json['title'] as String,
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      type: json['type'] as String,
      paymentMode: json['payment_mode'] as String? ?? 'cash',
      transactionDate: DateTime.parse(json['transaction_date'] as String),
      transactionTime: json['transaction_time'] as String?,
      note: json['note'] as String?,
      receiptUrl: json['receipt_url'] as String?,
      isRecurring: json['is_recurring'] as bool? ?? false,
      recurringType: json['recurring_type'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      categoryName: category?['name'] as String?,
      categoryIcon: category?['icon'] as String?,
      categoryColor: category?['color'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'category_id': categoryId,
    'title': title,
    'amount': amount,
    'type': type,
    'payment_mode': paymentMode,
    'transaction_date': transactionDate.toIso8601String().split('T')[0],
    'transaction_time': transactionTime,
    'note': note,
    'receipt_url': receiptUrl,
    'is_recurring': isRecurring,
    'recurring_type': recurringType,
  };
}
