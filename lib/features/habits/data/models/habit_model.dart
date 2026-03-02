import '../../domain/entities/habit_entity.dart';

class HabitModel extends HabitEntity {
  const HabitModel({
    required super.id,
    required super.userId,
    required super.name,
    super.description,
    required super.icon,
    required super.color,
    required super.category,
    required super.frequency,
    required super.timeOfDay,
    super.targetCount,
    super.reminderTime,
    super.isActive,
    required super.createdAt,
  });

  factory HabitModel.fromJson(Map<String, dynamic> json) {
    return HabitModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String? ?? '📌',
      color: json['color'] as String? ?? '#6C63FF',
      category: json['category'] as String? ?? 'general',
      frequency: json['frequency'] as String? ?? 'daily',
      timeOfDay: json['time_of_day'] as String? ?? 'anytime',
      targetCount: (json['target_count'] as num?)?.toInt() ?? 1,
      reminderTime: json['reminder_time'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'description': description,
      'icon': icon,
      'color': color,
      'category': category,
      'frequency': frequency,
      'time_of_day': timeOfDay,
      'target_count': targetCount,
      'reminder_time': reminderTime,
      'is_active': isActive,
    };
  }

  factory HabitModel.fromEntity(HabitEntity e) {
    return HabitModel(
      id: e.id,
      userId: e.userId,
      name: e.name,
      description: e.description,
      icon: e.icon,
      color: e.color,
      category: e.category,
      frequency: e.frequency,
      timeOfDay: e.timeOfDay,
      targetCount: e.targetCount,
      reminderTime: e.reminderTime,
      isActive: e.isActive,
      createdAt: e.createdAt,
    );
  }
}
