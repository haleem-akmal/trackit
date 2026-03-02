import 'package:supabase_flutter/supabase_flutter.dart';

/// Dashboard data source — aggregates daily stats from multiple tables
class DashboardDataSource {
  final SupabaseClient _client;

  DashboardDataSource({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  /// Fetch which trackers the user has enabled
  Future<Map<String, bool>> getEnabledTrackers(String userId) async {
    final row = await _client
        .from('user_trackers')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (row == null) {
      return {
        'habit_tracker': true,
        'expense_tracker': true,
        'todo_tracker': true,
        'study_tracker': false,
        'water_tracker': false,
        'mood_tracker': false,
        'sleep_tracker': false,
        'fitness_tracker': false,
        'reading_tracker': false,
        'goal_tracker': false,
      };
    }

    return {
      'habit_tracker': row['habit_tracker'] as bool? ?? true,
      'expense_tracker': row['expense_tracker'] as bool? ?? true,
      'todo_tracker': row['todo_tracker'] as bool? ?? true,
      'study_tracker': row['study_tracker'] as bool? ?? false,
      'water_tracker': row['water_tracker'] as bool? ?? false,
      'mood_tracker': row['mood_tracker'] as bool? ?? false,
      'sleep_tracker': row['sleep_tracker'] as bool? ?? false,
      'fitness_tracker': row['fitness_tracker'] as bool? ?? false,
      'reading_tracker': row['reading_tracker'] as bool? ?? false,
      'goal_tracker': row['goal_tracker'] as bool? ?? false,
    };
  }

  /// Fetch user profile for greeting
  Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final row = await _client
        .from('profiles')
        .select('full_name, avatar_url, total_streak')
        .eq('id', userId)
        .maybeSingle();

    return row ?? {'full_name': 'User', 'avatar_url': null, 'total_streak': 0};
  }

  /// Habits: total active habits vs completed today
  Future<Map<String, int>> getHabitStats(String userId, String today) async {
    final habits = await _client
        .from('habits')
        .select('id')
        .eq('user_id', userId)
        .eq('is_active', true);

    final totalHabits = (habits as List).length;

    final logs = await _client
        .from('habit_logs')
        .select('id')
        .eq('user_id', userId)
        .eq('log_date', today)
        .eq('is_completed', true);

    final completedToday = (logs as List).length;

    return {'total': totalHabits, 'completed': completedToday};
  }

  /// Expenses: sum of today's expenses
  Future<double> getTodayExpenses(String userId, String today) async {
    final rows = await _client
        .from('transactions')
        .select('amount')
        .eq('user_id', userId)
        .eq('transaction_date', today)
        .eq('type', 'expense');

    double total = 0;
    for (final r in (rows as List)) {
      total += (r['amount'] as num?)?.toDouble() ?? 0;
    }
    return total;
  }

  /// Tasks: due today vs completed
  Future<Map<String, int>> getTaskStats(String userId, String today) async {
    final tasks = await _client
        .from('tasks')
        .select('id, is_completed')
        .eq('user_id', userId)
        .eq('due_date', today);

    final list = tasks as List;
    final total = list.length;
    final completed = list.where((t) => t['is_completed'] == true).length;

    return {'total': total, 'completed': completed};
  }

  /// Study: sum of minutes studied today
  Future<int> getTodayStudyMinutes(String userId, String today) async {
    final rows = await _client
        .from('study_sessions')
        .select('duration_min')
        .eq('user_id', userId)
        .eq('session_date', today);

    int total = 0;
    for (final r in (rows as List)) {
      total += (r['duration_min'] as num?)?.toInt() ?? 0;
    }
    return total;
  }

  /// Water: sum of ml consumed today
  Future<int> getTodayWaterMl(String userId, String today) async {
    final rows = await _client
        .from('water_logs')
        .select('amount_ml')
        .eq('user_id', userId)
        .eq('log_date', today);

    int total = 0;
    for (final r in (rows as List)) {
      total += (r['amount_ml'] as num?)?.toInt() ?? 0;
    }
    return total;
  }

  /// Mood: fetch today's mood emoji
  Future<String?> getTodayMood(String userId, String today) async {
    final row = await _client
        .from('mood_logs')
        .select('mood_emoji')
        .eq('user_id', userId)
        .eq('log_date', today)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    return row?['mood_emoji'] as String?;
  }

  /// Sleep: fetch last night's sleep duration
  Future<int> getTodaySleepMinutes(String userId, String today) async {
    final row = await _client
        .from('sleep_logs')
        .select('duration_min')
        .eq('user_id', userId)
        .eq('log_date', today)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    return (row?['duration_min'] as num?)?.toInt() ?? 0;
  }
}
