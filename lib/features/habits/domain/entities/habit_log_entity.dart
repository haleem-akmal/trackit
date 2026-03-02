import 'package:equatable/equatable.dart';

/// Core habit log entity
class HabitLogEntity extends Equatable {
  final String id;
  final String userId;
  final String habitId;
  final DateTime logDate;
  final bool isCompleted;
  final String? notes;
  final DateTime createdAt;

  const HabitLogEntity({
    required this.id,
    required this.userId,
    required this.habitId,
    required this.logDate,
    this.isCompleted = false,
    this.notes,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    habitId,
    logDate,
    isCompleted,
    notes,
    createdAt,
  ];
}
