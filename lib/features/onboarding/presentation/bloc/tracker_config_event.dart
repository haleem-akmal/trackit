part of 'tracker_config_bloc.dart';

abstract class TrackerConfigEvent extends Equatable {
  const TrackerConfigEvent();

  @override
  List<Object?> get props => [];
}

class LoadTrackerConfig extends TrackerConfigEvent {
  const LoadTrackerConfig();
}

class ToggleTracker extends TrackerConfigEvent {
  final String trackerKey;

  const ToggleTracker(this.trackerKey);

  @override
  List<Object?> get props => [trackerKey];
}

class SaveTrackers extends TrackerConfigEvent {
  const SaveTrackers();
}
