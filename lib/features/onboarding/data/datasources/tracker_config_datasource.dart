import 'package:supabase_flutter/supabase_flutter.dart';

/// Data source for user tracker config (user_trackers table)
abstract class TrackerConfigDataSource {
  Future<Map<String, bool>> getTrackerConfig(String userId);
  Future<void> saveTrackerConfig(String userId, Map<String, bool> config);
}

class TrackerConfigDataSourceImpl implements TrackerConfigDataSource {
  final SupabaseClient _client;

  TrackerConfigDataSourceImpl({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  @override
  Future<Map<String, bool>> getTrackerConfig(String userId) async {
    final row = await _client
        .from('user_trackers')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (row == null) return _defaults;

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

  @override
  Future<void> saveTrackerConfig(
    String userId,
    Map<String, bool> config,
  ) async {
    await _client.from('user_trackers').upsert({
      'user_id': userId,
      ...config,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  static const _defaults = {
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
