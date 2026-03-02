import 'package:intl/intl.dart';

/// Date utility helpers for TrackIt
class AppDateUtils {
  AppDateUtils._();

  // ─── Formatters ──────────────────────────────
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDate = DateFormat('MMM dd, yyyy');
  static final DateFormat _displayDateShort = DateFormat('MMM dd');
  static final DateFormat _timeFormat = DateFormat('hh:mm a');
  static final DateFormat _time24Format = DateFormat('HH:mm');
  static final DateFormat _dayMonth = DateFormat('dd MMM');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');
  static final DateFormat _dayOfWeek = DateFormat('EEEE');
  static final DateFormat _dayOfWeekShort = DateFormat('EEE');
  static final DateFormat _fullDateTime = DateFormat('MMM dd, yyyy hh:mm a');

  // ─── Format Methods ──────────────────────────
  static String formatDate(DateTime date) => _dateFormat.format(date);
  static String formatDisplayDate(DateTime date) => _displayDate.format(date);
  static String formatDisplayDateShort(DateTime date) =>
      _displayDateShort.format(date);
  static String formatTime(DateTime date) => _timeFormat.format(date);
  static String formatTime24(DateTime date) => _time24Format.format(date);
  static String formatDayMonth(DateTime date) => _dayMonth.format(date);
  static String formatMonthYear(DateTime date) => _monthYear.format(date);
  static String formatDayOfWeek(DateTime date) => _dayOfWeek.format(date);
  static String formatDayOfWeekShort(DateTime date) =>
      _dayOfWeekShort.format(date);
  static String formatFullDateTime(DateTime date) => _fullDateTime.format(date);

  // ─── Parse Methods ───────────────────────────
  static DateTime parseDate(String date) => _dateFormat.parse(date);

  // ─── Comparison Helpers ──────────────────────
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day;
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Get relative date string (Today, Yesterday, or formatted date)
  static String getRelativeDateString(DateTime date) {
    if (isToday(date)) return 'Today';
    if (isYesterday(date)) return 'Yesterday';
    if (isTomorrow(date)) return 'Tomorrow';
    return formatDisplayDate(date);
  }

  /// Get start of the current week (Monday)
  static DateTime getStartOfWeek([DateTime? date]) {
    final d = date ?? DateTime.now();
    return DateTime(d.year, d.month, d.day - (d.weekday - 1));
  }

  /// Get start of month
  static DateTime getStartOfMonth([DateTime? date]) {
    final d = date ?? DateTime.now();
    return DateTime(d.year, d.month, 1);
  }

  /// Get number of days in a month
  static int getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Get list of dates in a week starting from Monday
  static List<DateTime> getWeekDates([DateTime? date]) {
    final start = getStartOfWeek(date);
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }
}
