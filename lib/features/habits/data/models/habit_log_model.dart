import '../../domain/entities/habit_log_entity.dart';

class HabitLogModel extends HabitLogEntity {
  const HabitLogModel({
    required super.id,
    required super.userId,
    required super.habitId,
    required super.logDate,
    super.isCompleted,
    super.notes,
    required super.createdAt,
  });

  factory HabitLogModel.fromJson(Map<String, dynamic> json) {
    return HabitLogModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      habitId: json['habit_id'] as String,
      logDate: DateTime.parse(json['log_date'] as String),
      isCompleted: json['is_completed'] as bool? ?? false,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'habit_id': habitId,
      'log_date': logDate.toIso8601String().split('T').first,
      'is_completed': isCompleted,
      'notes': notes,
    };
  }
}
