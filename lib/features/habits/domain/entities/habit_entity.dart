import 'package:equatable/equatable.dart';

/// Core habit entity
class HabitEntity extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String icon;
  final String color;
  final String category;
  final String frequency;
  final String timeOfDay;
  final int targetCount;
  final String? reminderTime;
  final bool isActive;
  final DateTime createdAt;

  const HabitEntity({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.icon,
    required this.color,
    required this.category,
    required this.frequency,
    required this.timeOfDay,
    this.targetCount = 1,
    this.reminderTime,
    this.isActive = true,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    description,
    icon,
    color,
    category,
    frequency,
    timeOfDay,
    targetCount,
    reminderTime,
    isActive,
    createdAt,
  ];
}
