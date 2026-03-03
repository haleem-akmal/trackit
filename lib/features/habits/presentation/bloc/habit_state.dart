part of 'habit_bloc.dart';

abstract class HabitState extends Equatable {
  const HabitState();
  @override
  List<Object?> get props => [];
}

class HabitInitial extends HabitState {
  const HabitInitial();
}

class HabitLoading extends HabitState {
  const HabitLoading();
}

class HabitLoaded extends HabitState {
  final List<HabitEntity> habits;
  final List<HabitLogEntity> todayLogs;
  final DateTime selectedDate;

  const HabitLoaded({
    required this.habits,
    required this.todayLogs,
    required this.selectedDate,
  });

  bool isCompletedToday(String habitId) {
    return todayLogs.any((l) => l.habitId == habitId && l.isCompleted);
  }

  int get completedCount => todayLogs.where((l) => l.isCompleted).length;

  @override
  List<Object?> get props => [habits, todayLogs, selectedDate];
}

class HabitDetailLoading extends HabitState {
  const HabitDetailLoading();
}

class HabitDetailLoaded extends HabitState {
  final HabitEntity habit;
  final Map<String, dynamic> stats;
  final List<HabitLogEntity> logs;

  const HabitDetailLoaded({
    required this.habit,
    required this.stats,
    required this.logs,
  });

  @override
  List<Object?> get props => [habit, stats, logs];
}

class HabitError extends HabitState {
  final String message;
  const HabitError(this.message);
  @override
  List<Object?> get props => [message];
}
