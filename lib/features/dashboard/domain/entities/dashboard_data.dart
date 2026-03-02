import 'package:equatable/equatable.dart';

/// Aggregated dashboard data for a single day
class DashboardData extends Equatable {
  final String userName;
  final String? avatarUrl;
  final int streak;
  final Map<String, bool> enabledTrackers;

  // Habits
  final int habitsTotal;
  final int habitsCompleted;

  // Expenses
  final double todayExpenses;

  // Tasks
  final int tasksTotal;
  final int tasksCompleted;

  // Study
  final int studyMinutes;

  // Water
  final int waterMl;

  // Mood
  final String? moodEmoji;

  // Sleep
  final int sleepMinutes;

  const DashboardData({
    required this.userName,
    this.avatarUrl,
    this.streak = 0,
    this.enabledTrackers = const {},
    this.habitsTotal = 0,
    this.habitsCompleted = 0,
    this.todayExpenses = 0,
    this.tasksTotal = 0,
    this.tasksCompleted = 0,
    this.studyMinutes = 0,
    this.waterMl = 0,
    this.moodEmoji,
    this.sleepMinutes = 0,
  });

  /// Calculate overall completion percentage
  double get overallProgress {
    int trackersDone = 0;
    int trackersCount = 0;

    if (enabledTrackers['habit_tracker'] == true && habitsTotal > 0) {
      trackersCount++;
      if (habitsCompleted >= habitsTotal) trackersDone++;
    }
    if (enabledTrackers['todo_tracker'] == true && tasksTotal > 0) {
      trackersCount++;
      if (tasksCompleted >= tasksTotal) trackersDone++;
    }
    if (enabledTrackers['water_tracker'] == true) {
      trackersCount++;
      if (waterMl >= 2500) trackersDone++;
    }
    if (enabledTrackers['mood_tracker'] == true) {
      trackersCount++;
      if (moodEmoji != null) trackersDone++;
    }
    if (enabledTrackers['sleep_tracker'] == true) {
      trackersCount++;
      if (sleepMinutes > 0) trackersDone++;
    }

    if (trackersCount == 0) return 0;
    return trackersDone / trackersCount;
  }

  @override
  List<Object?> get props => [
    userName,
    avatarUrl,
    streak,
    enabledTrackers,
    habitsTotal,
    habitsCompleted,
    todayExpenses,
    tasksTotal,
    tasksCompleted,
    studyMinutes,
    waterMl,
    moodEmoji,
    sleepMinutes,
  ];
}
