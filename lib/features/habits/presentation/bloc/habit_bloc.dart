import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/usecases/add_habit_usecase.dart';
import '../../domain/usecases/delete_habit_usecase.dart';
import '../../domain/usecases/get_habit_stats_usecase.dart';
import '../../domain/usecases/get_habits_usecase.dart';
import '../../domain/usecases/toggle_habit_usecase.dart';
import '../../domain/usecases/update_habit_usecase.dart';
import '../../domain/repositories/habit_repository.dart';

part 'habit_event.dart';
part 'habit_state.dart';

class HabitBloc extends Bloc<HabitEvent, HabitState> {
  final GetHabitsUseCase getHabits;
  final AddHabitUseCase addHabit;
  final UpdateHabitUseCase updateHabit;
  final DeleteHabitUseCase deleteHabit;
  final ToggleHabitUseCase toggleHabit;
  final GetHabitStatsUseCase getHabitStats;
  final HabitRepository repository;

  HabitBloc({
    required this.getHabits,
    required this.addHabit,
    required this.updateHabit,
    required this.deleteHabit,
    required this.toggleHabit,
    required this.getHabitStats,
    required this.repository,
  }) : super(const HabitInitial()) {
    on<LoadHabits>(_onLoad);
    on<LoadHabitsForDate>(_onLoadForDate);
    on<AddHabitEvent>(_onAdd);
    on<UpdateHabitEvent>(_onUpdate);
    on<DeleteHabitEvent>(_onDelete);
    on<ToggleHabitEvent>(_onToggle, transformer: droppable());
    on<LoadHabitDetail>(_onLoadDetail);
    on<UpdateHabitLogNoteEvent>(_onUpdateNote);
  }

  Future<void> _onLoad(LoadHabits event, Emitter<HabitState> emit) async {
    final date = state is HabitLoaded
        ? (state as HabitLoaded).selectedDate
        : DateTime.now();
    add(LoadHabitsForDate(date));
  }

  Future<void> _onLoadForDate(
    LoadHabitsForDate event,
    Emitter<HabitState> emit,
  ) async {
    emit(const HabitLoading());

    final habitsResult = await getHabits();
    final todayLogsResult = await repository.getLogsByDate(event.date);

    habitsResult.fold((failure) => emit(HabitError(failure.message)), (habits) {
      final todayLogs = todayLogsResult.fold(
        (_) => <HabitLogEntity>[],
        (logs) => logs,
      );
      emit(
        HabitLoaded(
          habits: habits,
          todayLogs: todayLogs,
          selectedDate: event.date,
        ),
      );
    });
  }

  Future<void> _onUpdateNote(
    UpdateHabitLogNoteEvent event,
    Emitter<HabitState> emit,
  ) async {
    if (state is! HabitLoaded) return;
    final currentState = state as HabitLoaded;

    // Optimistic update
    final updatedLogs = List<HabitLogEntity>.from(currentState.todayLogs);
    final existingIndex = updatedLogs.indexWhere(
      (l) => l.habitId == event.habitId,
    );

    if (existingIndex >= 0) {
      final existing = updatedLogs[existingIndex];
      updatedLogs[existingIndex] = HabitLogEntity(
        id: existing.id,
        userId: existing.userId,
        habitId: existing.habitId,
        logDate: existing.logDate,
        isCompleted: existing.isCompleted,
        notes: event.note,
        createdAt: existing.createdAt,
      );
    } else {
      updatedLogs.add(
        HabitLogEntity(
          id: 'temp_${event.habitId}',
          userId: Supabase.instance.client.auth.currentUser?.id ?? '',
          habitId: event.habitId,
          logDate: event.date,
          isCompleted: false,
          notes: event.note,
          createdAt: DateTime.now(),
        ),
      );
    }

    emit(
      HabitLoaded(
        habits: currentState.habits,
        todayLogs: updatedLogs,
        selectedDate: currentState.selectedDate,
      ),
    );

    // Sync with server
    final result = await repository.updateHabitLogNote(
      habitId: event.habitId,
      date: event.date,
      note: event.note,
    );

    result.fold((failure) {
      // Revert on error
      add(LoadHabitsForDate(event.date));
    }, (_) {});
  }

  Future<void> _onAdd(AddHabitEvent event, Emitter<HabitState> emit) async {
    final result = await addHabit(event.habit);
    result.fold(
      (failure) => emit(HabitError(failure.message)),
      (_) => add(const LoadHabits()),
    );
  }

  Future<void> _onUpdate(
    UpdateHabitEvent event,
    Emitter<HabitState> emit,
  ) async {
    final result = await updateHabit(event.habit);
    result.fold(
      (failure) => emit(HabitError(failure.message)),
      (_) => add(const LoadHabits()),
    );
  }

  Future<void> _onDelete(
    DeleteHabitEvent event,
    Emitter<HabitState> emit,
  ) async {
    final result = await deleteHabit(event.habitId);
    result.fold(
      (failure) => emit(HabitError(failure.message)),
      (_) => add(const LoadHabits()),
    );
  }

  /// Optimistic toggle: immediately flip UI, then sync with server
  Future<void> _onToggle(
    ToggleHabitEvent event,
    Emitter<HabitState> emit,
  ) async {
    if (state is! HabitLoaded) return;
    final currentState = state as HabitLoaded;

    // Optimistic update
    final updatedLogs = List<HabitLogEntity>.from(currentState.todayLogs);
    final existingIndex = updatedLogs.indexWhere(
      (l) => l.habitId == event.habitId,
    );

    if (existingIndex >= 0) {
      final existing = updatedLogs[existingIndex];
      updatedLogs[existingIndex] = HabitLogEntity(
        id: existing.id,
        userId: existing.userId,
        habitId: existing.habitId,
        logDate: existing.logDate,
        isCompleted: event.isCompleted,
        notes: existing.notes,
        createdAt: existing.createdAt,
      );
    } else {
      updatedLogs.add(
        HabitLogEntity(
          id: 'temp_${event.habitId}',
          userId: Supabase.instance.client.auth.currentUser?.id ?? '',
          habitId: event.habitId,
          logDate: event.date,
          isCompleted: event.isCompleted,
          createdAt: DateTime.now(),
        ),
      );
    }

    emit(
      HabitLoaded(
        habits: currentState.habits,
        todayLogs: updatedLogs,
        selectedDate: currentState.selectedDate,
      ),
    );

    // Sync with server
    final result = await toggleHabit(
      habitId: event.habitId,
      date: event.date,
      isCompleted: event.isCompleted,
    );

    result.fold(
      (_) {
        // Revert on error (reload from server)
        add(const LoadHabits());
      },
      (log) {
        // Replace temp with real log
        if (state is HabitLoaded) {
          final s = state as HabitLoaded;
          final logs = List<HabitLogEntity>.from(s.todayLogs);
          final idx = logs.indexWhere((l) => l.habitId == log.habitId);
          if (idx >= 0) logs[idx] = log;
          emit(
            HabitLoaded(
              habits: s.habits,
              todayLogs: logs,
              selectedDate: s.selectedDate,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadDetail(
    LoadHabitDetail event,
    Emitter<HabitState> emit,
  ) async {
    emit(const HabitDetailLoading());

    try {
      final statsResult = await getHabitStats(event.habitId);
      final logsResult = await repository.getHabitLogs(event.habitId);

      // Try to find the habit from the cache or fetch
      final habitsResult = await getHabits();

      habitsResult.fold((failure) => emit(HabitError(failure.message)), (
        habits,
      ) {
        if (habits.isEmpty) {
          emit(const HabitError('Habit not found'));
          return;
        }

        final matchingHabits = habits.where((h) => h.id == event.habitId);
        final habit = matchingHabits.isNotEmpty
            ? matchingHabits.first
            : habits.first;

        final stats = statsResult.fold(
          (_) => <String, dynamic>{
            'currentStreak': 0,
            'bestStreak': 0,
            'totalCompleted': 0,
            'completionRate': 0.0,
          },
          (s) => s,
        );

        final logs = logsResult.fold((_) => <HabitLogEntity>[], (l) => l);

        emit(HabitDetailLoaded(habit: habit, stats: stats, logs: logs));
      });
    } catch (e) {
      emit(HabitError(e.toString()));
    }
  }
}
