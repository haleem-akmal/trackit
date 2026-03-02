import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/repositories/tracker_config_repository.dart';

part 'tracker_config_event.dart';
part 'tracker_config_state.dart';

class TrackerConfigBloc extends Bloc<TrackerConfigEvent, TrackerConfigState> {
  final TrackerConfigRepository repository;

  TrackerConfigBloc({required this.repository})
    : super(const TrackerConfigInitial()) {
    on<LoadTrackerConfig>(_onLoad);
    on<ToggleTracker>(_onToggle);
    on<SaveTrackers>(_onSave);
  }

  Future<void> _onLoad(
    LoadTrackerConfig event,
    Emitter<TrackerConfigState> emit,
  ) async {
    emit(const TrackerConfigLoading());
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      // Use defaults
      emit(
        const TrackerConfigLoaded(
          config: {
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
          },
        ),
      );
      return;
    }

    final result = await repository.getTrackerConfig(userId);
    result.fold(
      (failure) => emit(TrackerConfigError(failure.message)),
      (config) => emit(TrackerConfigLoaded(config: config)),
    );
  }

  Future<void> _onToggle(
    ToggleTracker event,
    Emitter<TrackerConfigState> emit,
  ) async {
    if (state is TrackerConfigLoaded) {
      final current = (state as TrackerConfigLoaded).config;
      final updated = Map<String, bool>.from(current);
      updated[event.trackerKey] = !(updated[event.trackerKey] ?? false);
      emit(TrackerConfigLoaded(config: updated));
    }
  }

  Future<void> _onSave(
    SaveTrackers event,
    Emitter<TrackerConfigState> emit,
  ) async {
    if (state is TrackerConfigLoaded) {
      final config = (state as TrackerConfigLoaded).config;
      emit(TrackerConfigSaving(config: config));

      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        emit(const TrackerConfigError('No authenticated user'));
        return;
      }

      final result = await repository.saveTrackerConfig(userId, config);
      result.fold(
        (failure) => emit(TrackerConfigError(failure.message)),
        (_) => emit(TrackerConfigSaved(config: config)),
      );
    }
  }
}
