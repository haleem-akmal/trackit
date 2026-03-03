import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/expense_category_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../../domain/entities/transaction_entity.dart';

abstract class ExpenseRemoteDataSource {
  Future<List<ExpenseCategoryModel>> getCategories(String userId);
  Future<List<TransactionModel>> getTransactions({
    required String userId,
    required DateTime start,
    required DateTime end,
  });
  Future<TransactionModel> addTransaction(TransactionEntity tx);
  Future<TransactionModel> updateTransaction(TransactionEntity tx);
  Future<void> deleteTransaction(String id);
  Future<Map<String, double>> getBalance({
    required String userId,
    required DateTime start,
    required DateTime end,
  });
  Future<List<Map<String, dynamic>>> getCategoryBreakdown({
    required String userId,
    required DateTime start,
    required DateTime end,
  });
  Future<List<BudgetModel>> getBudgets({
    required String userId,
    required int month,
    required int year,
  });
  Future<List<Map<String, dynamic>>> getDailyTotals({
    required String userId,
    required DateTime start,
    required DateTime end,
  });
}

class ExpenseRemoteDataSourceImpl implements ExpenseRemoteDataSource {
  final SupabaseClient _client;

  ExpenseRemoteDataSourceImpl({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  @override
  Future<List<ExpenseCategoryModel>> getCategories(String userId) async {
    final data = await _client
        .from('expense_categories')
        .select()
        .eq('user_id', userId)
        .order('sort_order');
    return data.map((e) => ExpenseCategoryModel.fromJson(e)).toList();
  }

  @override
  Future<List<TransactionModel>> getTransactions({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) async {
    final data = await _client
        .from('transactions')
        .select('*, expense_categories(name, icon, color)')
        .eq('user_id', userId)
        .gte('transaction_date', start.toIso8601String().split('T')[0])
        .lte('transaction_date', end.toIso8601String().split('T')[0])
        .order('transaction_date', ascending: false)
        .order('created_at', ascending: false);
    return data.map((e) => TransactionModel.fromJson(e)).toList();
  }

  @override
  Future<TransactionModel> addTransaction(TransactionEntity tx) async {
    final model = TransactionModel(
      id: '',
      userId: tx.userId,
      categoryId: tx.categoryId,
      title: tx.title,
      amount: tx.amount,
      type: tx.type,
      paymentMode: tx.paymentMode,
      transactionDate: tx.transactionDate,
      transactionTime: tx.transactionTime,
      note: tx.note,
      createdAt: DateTime.now(),
    );
    final data = await _client
        .from('transactions')
        .insert(model.toJson())
        .select('*, expense_categories(name, icon, color)')
        .single();
    return TransactionModel.fromJson(data);
  }

  @override
  Future<TransactionModel> updateTransaction(TransactionEntity tx) async {
    final model = TransactionModel(
      id: tx.id,
      userId: tx.userId,
      categoryId: tx.categoryId,
      title: tx.title,
      amount: tx.amount,
      type: tx.type,
      paymentMode: tx.paymentMode,
      transactionDate: tx.transactionDate,
      transactionTime: tx.transactionTime,
      note: tx.note,
      createdAt: tx.createdAt,
    );
    final data = await _client
        .from('transactions')
        .update(model.toJson())
        .eq('id', tx.id)
        .select('*, expense_categories(name, icon, color)')
        .single();
    return TransactionModel.fromJson(data);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _client.from('transactions').delete().eq('id', id);
  }

  @override
  Future<Map<String, double>> getBalance({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) async {
    final startStr = start.toIso8601String().split('T')[0];
    final endStr = end.toIso8601String().split('T')[0];

    final data = await _client
        .from('transactions')
        .select('type, amount')
        .eq('user_id', userId)
        .gte('transaction_date', startStr)
        .lte('transaction_date', endStr);

    double income = 0;
    double expense = 0;

    for (final row in data) {
      final amt = double.tryParse(row['amount'].toString()) ?? 0;
      if (row['type'] == 'income') {
        income += amt;
      } else {
        expense += amt;
      }
    }

    return {'income': income, 'expense': expense, 'balance': income - expense};
  }

  @override
  Future<List<Map<String, dynamic>>> getCategoryBreakdown({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) async {
    final startStr = start.toIso8601String().split('T')[0];
    final endStr = end.toIso8601String().split('T')[0];

    final data = await _client
        .from('transactions')
        .select('amount, expense_categories(name, icon, color)')
        .eq('user_id', userId)
        .eq('type', 'expense')
        .gte('transaction_date', startStr)
        .lte('transaction_date', endStr);

    // Group by category
    final Map<String, Map<String, dynamic>> grouped = {};
    for (final row in data) {
      final cat = row['expense_categories'] as Map<String, dynamic>?;
      final name = cat?['name'] ?? 'Other';
      final amt = double.tryParse(row['amount'].toString()) ?? 0;

      if (grouped.containsKey(name)) {
        grouped[name]!['amount'] = (grouped[name]!['amount'] as double) + amt;
      } else {
        grouped[name] = {
          'name': name,
          'icon': cat?['icon'] ?? '🎁',
          'color': cat?['color'] ?? '#636E72',
          'amount': amt,
        };
      }
    }

    final result = grouped.values.toList();
    result.sort(
      (a, b) => (b['amount'] as double).compareTo(a['amount'] as double),
    );
    return result;
  }

  @override
  Future<List<BudgetModel>> getBudgets({
    required String userId,
    required int month,
    required int year,
  }) async {
    final budgetsData = await _client
        .from('budgets')
        .select('*, expense_categories(name, icon, color)')
        .eq('user_id', userId)
        .eq('month', month)
        .eq('year', year);

    // For each budget, calculate spent in that month
    final startDate = DateTime(year, month, 1).toIso8601String().split('T')[0];
    final endDate = DateTime(
      year,
      month + 1,
      0,
    ).toIso8601String().split('T')[0];

    final List<BudgetModel> budgets = [];
    for (final b in budgetsData) {
      final categoryId = b['category_id'] as String?;
      double spent = 0;

      if (categoryId != null) {
        final spentData = await _client
            .from('transactions')
            .select('amount')
            .eq('user_id', userId)
            .eq('category_id', categoryId)
            .eq('type', 'expense')
            .gte('transaction_date', startDate)
            .lte('transaction_date', endDate);

        for (final s in spentData) {
          spent += double.tryParse(s['amount'].toString()) ?? 0;
        }
      }

      budgets.add(BudgetModel.fromJson(b, spent: spent));
    }

    return budgets;
  }

  @override
  Future<List<Map<String, dynamic>>> getDailyTotals({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) async {
    final startStr = start.toIso8601String().split('T')[0];
    final endStr = end.toIso8601String().split('T')[0];

    final data = await _client
        .from('transactions')
        .select('transaction_date, amount, type')
        .eq('user_id', userId)
        .gte('transaction_date', startStr)
        .lte('transaction_date', endStr)
        .order('transaction_date');

    // Group by date
    final Map<String, double> dailyExpenses = {};
    for (final row in data) {
      if (row['type'] == 'expense') {
        final date = row['transaction_date'] as String;
        final amt = double.tryParse(row['amount'].toString()) ?? 0;
        dailyExpenses[date] = (dailyExpenses[date] ?? 0) + amt;
      }
    }

    return dailyExpenses.entries
        .map((e) => {'date': e.key, 'amount': e.value})
        .toList();
  }
}
