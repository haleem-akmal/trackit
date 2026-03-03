import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/habit_entity.dart';
import '../models/habit_model.dart';
import '../models/habit_log_model.dart';

/// Remote data source: Supabase CRUD for habits + habit_logs
abstract class HabitRemoteDataSource {
  Future<List<HabitModel>> getHabits(String userId);
  Future<HabitModel> addHabit(HabitEntity habit);
  Future<HabitModel> updateHabit(HabitEntity habit);
  Future<void> deleteHabit(String habitId);
  Future<List<HabitLogModel>> getHabitLogs(String habitId);
  Future<HabitLogModel> toggleHabitLog({
    required String userId,
    required String habitId,
    required DateTime date,
    required bool isCompleted,
  });
  Future<List<HabitLogModel>> getHabitLogsByRange({
    required String habitId,
    required DateTime start,
    required DateTime end,
  });
  Future<void> updateHabitLogNote({
    required String userId,
    required String habitId,
    required DateTime date,
    required String note,
  });
  Future<List<HabitLogModel>> getLogsByDate(String userId, DateTime date);
  Future<Map<String, dynamic>> getHabitStats(String userId, String habitId);
}

class HabitRemoteDataSourceImpl implements HabitRemoteDataSource {
  final SupabaseClient _client;

  HabitRemoteDataSourceImpl({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  @override
  Future<List<HabitModel>> getHabits(String userId) async {
    final rows = await _client
        .from('habits')
        .select()
        .eq('user_id', userId)
        .eq('is_active', true)
        .order('created_at');
    return (rows as List).map((r) => HabitModel.fromJson(r)).toList();
  }

  @override
  Future<HabitModel> addHabit(HabitEntity habit) async {
    final model = HabitModel.fromEntity(habit);
    final row = await _client
        .from('habits')
        .insert(model.toJson())
        .select()
        .single();
    return HabitModel.fromJson(row);
  }

  @override
  Future<HabitModel> updateHabit(HabitEntity habit) async {
    final model = HabitModel.fromEntity(habit);
    final row = await _client
        .from('habits')
        .update(model.toJson())
        .eq('id', habit.id)
        .select()
        .single();
    return HabitModel.fromJson(row);
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    await _client.from('habits').delete().eq('id', habitId);
  }

  @override
  Future<List<HabitLogModel>> getHabitLogs(String habitId) async {
    final rows = await _client
        .from('habit_logs')
        .select()
        .eq('habit_id', habitId)
        .order('log_date', ascending: false);
    return (rows as List).map((r) => HabitLogModel.fromJson(r)).toList();
  }

  @override
  Future<HabitLogModel> toggleHabitLog({
    required String userId,
    required String habitId,
    required DateTime date,
    required bool isCompleted,
  }) async {
    final dateStr = date.toIso8601String().split('T').first;

    // Check if log exists
    final existing = await _client
        .from('habit_logs')
        .select()
        .eq('habit_id', habitId)
        .eq('user_id', userId)
        .eq('log_date', dateStr)
        .maybeSingle();

    if (existing != null) {
      // Update existing
      final row = await _client
          .from('habit_logs')
          .update({'is_completed': isCompleted})
          .eq('id', existing['id'])
          .select()
          .single();
      return HabitLogModel.fromJson(row);
    } else {
      // Insert new
      final row = await _client
          .from('habit_logs')
          .insert({
            'user_id': userId,
            'habit_id': habitId,
            'log_date': dateStr,
            'is_completed': isCompleted,
          })
          .select()
          .single();
      return HabitLogModel.fromJson(row);
    }
  }

  @override
  Future<List<HabitLogModel>> getHabitLogsByRange({
    required String habitId,
    required DateTime start,
    required DateTime end,
  }) async {
    final startStr = start.toIso8601String().split('T').first;
    final endStr = end.toIso8601String().split('T').first;

    final rows = await _client
        .from('habit_logs')
        .select()
        .eq('habit_id', habitId)
        .gte('log_date', startStr)
        .lte('log_date', endStr)
        .order('log_date');
    return (rows as List).map((r) => HabitLogModel.fromJson(r)).toList();
  }

  @override
  Future<List<HabitLogModel>> getLogsByDate(
    String userId,
    DateTime date,
  ) async {
    final dateStr = date.toIso8601String().split('T').first;
    final rows = await _client
        .from('habit_logs')
        .select()
        .eq('user_id', userId)
        .eq('log_date', dateStr);
    return (rows as List).map((r) => HabitLogModel.fromJson(r)).toList();
  }

  @override
  Future<Map<String, dynamic>> getHabitStats(
    String userId,
    String habitId,
  ) async {
    final logs = await _client
        .from('habit_logs')
        .select()
        .eq('habit_id', habitId)
        .eq('user_id', userId)
        .eq('is_completed', true)
        .order('log_date', ascending: false);

    final completedDates =
        (logs as List)
            .map((r) => DateTime.parse(r['log_date'] as String))
            .toList()
          ..sort();

    if (completedDates.isEmpty) {
      return {
        'currentStreak': 0,
        'bestStreak': 0,
        'totalCompleted': 0,
        'completionRate': 0.0,
      };
    }

    // Current streak
    int currentStreak = 0;
    final today = DateTime.now();
    final todayUtc = DateTime.utc(today.year, today.month, today.day);

    final dateSet = completedDates
        .map((d) => DateTime.utc(d.year, d.month, d.day))
        .toSet();

    DateTime checkDate = todayUtc;
    if (!dateSet.contains(checkDate)) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    while (dateSet.contains(checkDate)) {
      currentStreak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    // Best streak
    int bestStreak = 0;
    int tempStreak = 1;
    final sortedDates = dateSet.toList()..sort();
    for (int i = 1; i < sortedDates.length; i++) {
      if (sortedDates[i].difference(sortedDates[i - 1]).inDays == 1) {
        tempStreak++;
      } else {
        if (tempStreak > bestStreak) bestStreak = tempStreak;
        tempStreak = 1;
      }
    }
    if (tempStreak > bestStreak) bestStreak = tempStreak;

    // Rate: completed / total days since first log
    final firstDate = sortedDates.first;
    final totalDays = todayUtc.difference(firstDate).inDays + 1;
    final rate = totalDays > 0 ? sortedDates.length / totalDays : 0.0;

    return {
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'totalCompleted': sortedDates.length,
      'completionRate': rate,
    };
  }

  @override
  Future<void> updateHabitLogNote({
    required String userId,
    required String habitId,
    required DateTime date,
    required String note,
  }) async {
    final dateStr = date.toIso8601String().split('T').first;
    await _client.from('habit_logs').upsert({
      'user_id': userId,
      'habit_id': habitId,
      'log_date': dateStr,
      'note': note,
    }, onConflict: 'habit_id, log_date');
  }
}
