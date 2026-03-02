/// App-wide constants for TrackIt
class AppConstants {
  AppConstants._();

  // ─── App Info ────────────────────────────────
  static const String appName = 'TrackIt';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'All-In-One Daily Tracker';

  // ─── Animation Durations ─────────────────────
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);
  static const Duration animVerySlow = Duration(milliseconds: 800);

  // ─── Spacing & Padding ───────────────────────
  static const double paddingXS = 4.0;
  static const double paddingSM = 8.0;
  static const double paddingMD = 12.0;
  static const double paddingLG = 16.0;
  static const double paddingXL = 20.0;
  static const double paddingXXL = 24.0;
  static const double paddingXXXL = 32.0;

  // ─── Border Radius ───────────────────────────
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;
  static const double radiusRound = 100.0;

  // ─── Icon Sizes ──────────────────────────────
  static const double iconSM = 16.0;
  static const double iconMD = 20.0;
  static const double iconLG = 24.0;
  static const double iconXL = 32.0;
  static const double iconXXL = 48.0;

  // ─── Hive Box Names ──────────────────────────
  static const String hiveHabitsBox = 'habits_box';
  static const String hiveExpensesBox = 'expenses_box';
  static const String hiveTodosBox = 'todos_box';
  static const String hiveSettingsBox = 'settings_box';
  static const String hiveProfileBox = 'profile_box';
  static const String hiveCacheBox = 'cache_box';

  // ─── Pagination ──────────────────────────────
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;

  // ─── Water Tracker ───────────────────────────
  static const int defaultWaterGoalMl = 2000;
  static const int glassAmountMl = 250;
  static const int bottleAmountMl = 500;
  static const int cupAmountMl = 150;

  // ─── Study Tracker ───────────────────────────
  static const int defaultPomodoroMinutes = 25;
  static const int defaultBreakMinutes = 5;
  static const int defaultLongBreakMinutes = 15;
  static const int pomodorosBeforeLongBreak = 4;

  // ─── Sleep Tracker ───────────────────────────
  static const double defaultSleepGoalHours = 7.5;
}
