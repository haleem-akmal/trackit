part of 'habit_bloc.dart';

abstract class HabitEvent extends Equatable {
  const HabitEvent();
  @override
  List<Object?> get props => [];
}

class LoadHabits extends HabitEvent {
  const LoadHabits();
}

class LoadHabitsForDate extends HabitEvent {
  final DateTime date;
  const LoadHabitsForDate(this.date);
  @override
  List<Object?> get props => [date];
}

class AddHabitEvent extends HabitEvent {
  final HabitEntity habit;
  const AddHabitEvent(this.habit);
  @override
  List<Object?> get props => [habit];
}

class UpdateHabitEvent extends HabitEvent {
  final HabitEntity habit;
  const UpdateHabitEvent(this.habit);
  @override
  List<Object?> get props => [habit];
}

class DeleteHabitEvent extends HabitEvent {
  final String habitId;
  const DeleteHabitEvent(this.habitId);
  @override
  List<Object?> get props => [habitId];
}

class ToggleHabitEvent extends HabitEvent {
  final String habitId;
  final DateTime date;
  final bool isCompleted;
  const ToggleHabitEvent({
    required this.habitId,
    required this.date,
    required this.isCompleted,
  });
  @override
  List<Object?> get props => [habitId, date, isCompleted];
}

class LoadHabitDetail extends HabitEvent {
  final String habitId;
  const LoadHabitDetail(this.habitId);
  @override
  List<Object?> get props => [habitId];
}

class UpdateHabitLogNoteEvent extends HabitEvent {
  final String habitId;
  final DateTime date;
  final String note;
  const UpdateHabitLogNoteEvent({
    required this.habitId,
    required this.date,
    required this.note,
  });
  @override
  List<Object?> get props => [habitId, date, note];
}
