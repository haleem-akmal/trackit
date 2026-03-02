import 'dart:convert';
import 'package:hive/hive.dart';

import '../models/habit_model.dart';
import '../models/habit_log_model.dart';

/// Local data source: Hive caching for habits + pending toggle ops
abstract class HabitLocalDataSource {
  Future<List<HabitModel>> getCachedHabits();
  Future<void> cacheHabits(List<HabitModel> habits);
  Future<List<HabitLogModel>> getCachedTodayLogs();
  Future<void> cacheTodayLogs(List<HabitLogModel> logs);
  Future<void> cachePendingToggle(Map<String, dynamic> toggle);
  Future<List<Map<String, dynamic>>> getPendingToggles();
  Future<void> clearPendingToggles();
}

class HabitLocalDataSourceImpl implements HabitLocalDataSource {
  static const String _habitsBoxName = 'habits_cache';
  static const String _logsBoxName = 'habit_logs_cache';
  static const String _pendingBoxName = 'habit_pending_toggles';

  @override
  Future<List<HabitModel>> getCachedHabits() async {
    final box = await Hive.openBox(_habitsBoxName);
    final raw = box.get('habits');
    if (raw == null) return [];
    final list = (jsonDecode(raw as String) as List);
    return list
        .map((e) => HabitModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheHabits(List<HabitModel> habits) async {
    final box = await Hive.openBox(_habitsBoxName);
    final json = habits
        .map(
          (h) => {
            'id': h.id,
            'user_id': h.userId,
            'name': h.name,
            'description': h.description,
            'icon': h.icon,
            'color': h.color,
            'category': h.category,
            'frequency': h.frequency,
            'time_of_day': h.timeOfDay,
            'target_count': h.targetCount,
            'reminder_time': h.reminderTime,
            'is_active': h.isActive,
            'created_at': h.createdAt.toIso8601String(),
          },
        )
        .toList();
    await box.put('habits', jsonEncode(json));
  }

  @override
  Future<List<HabitLogModel>> getCachedTodayLogs() async {
    final box = await Hive.openBox(_logsBoxName);
    final raw = box.get('today_logs');
    if (raw == null) return [];
    final list = (jsonDecode(raw as String) as List);
    return list
        .map((e) => HabitLogModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheTodayLogs(List<HabitLogModel> logs) async {
    final box = await Hive.openBox(_logsBoxName);
    final json = logs
        .map(
          (l) => {
            'id': l.id,
            'user_id': l.userId,
            'habit_id': l.habitId,
            'log_date': l.logDate.toIso8601String(),
            'is_completed': l.isCompleted,
            'notes': l.notes,
            'created_at': l.createdAt.toIso8601String(),
          },
        )
        .toList();
    await box.put('today_logs', jsonEncode(json));
  }

  @override
  Future<void> cachePendingToggle(Map<String, dynamic> toggle) async {
    final box = await Hive.openBox(_pendingBoxName);
    final existing = box.get('pending') as String?;
    final List list = existing != null ? jsonDecode(existing) as List : [];
    list.add(toggle);
    await box.put('pending', jsonEncode(list));
  }

  @override
  Future<List<Map<String, dynamic>>> getPendingToggles() async {
    final box = await Hive.openBox(_pendingBoxName);
    final raw = box.get('pending') as String?;
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  @override
  Future<void> clearPendingToggles() async {
    final box = await Hive.openBox(_pendingBoxName);
    await box.delete('pending');
  }
}
