part of 'tracker_config_bloc.dart';

abstract class TrackerConfigState extends Equatable {
  const TrackerConfigState();

  @override
  List<Object?> get props => [];
}

class TrackerConfigInitial extends TrackerConfigState {
  const TrackerConfigInitial();
}

class TrackerConfigLoading extends TrackerConfigState {
  const TrackerConfigLoading();
}

class TrackerConfigLoaded extends TrackerConfigState {
  final Map<String, bool> config;

  const TrackerConfigLoaded({required this.config});

  int get selectedCount => config.values.where((v) => v).length;

  @override
  List<Object?> get props => [config];
}

class TrackerConfigSaving extends TrackerConfigState {
  final Map<String, bool> config;

  const TrackerConfigSaving({required this.config});

  @override
  List<Object?> get props => [config];
}

class TrackerConfigSaved extends TrackerConfigState {
  final Map<String, bool> config;

  const TrackerConfigSaved({required this.config});

  @override
  List<Object?> get props => [config];
}

class TrackerConfigError extends TrackerConfigState {
  final String message;

  const TrackerConfigError(this.message);

  @override
  List<Object?> get props => [message];
}
