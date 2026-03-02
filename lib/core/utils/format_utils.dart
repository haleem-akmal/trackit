import 'package:intl/intl.dart';

/// Formatting utility helpers for TrackIt
class FormatUtils {
  FormatUtils._();

  /// Format currency with symbol
  static String formatCurrency(double amount, {String symbol = 'Rs '}) {
    final formatter = NumberFormat.currency(symbol: symbol, decimalDigits: 2);
    return formatter.format(amount);
  }

  /// Format compact currency (e.g., 1.2K, 3.5M)
  static String formatCompactCurrency(double amount, {String symbol = 'Rs '}) {
    final formatter = NumberFormat.compactCurrency(symbol: symbol);
    return formatter.format(amount);
  }

  /// Format number with commas
  static String formatNumber(num number) {
    return NumberFormat('#,##0').format(number);
  }

  /// Format percentage
  static String formatPercentage(double value, {int decimals = 1}) {
    return '${value.toStringAsFixed(decimals)}%';
  }

  /// Format duration from minutes to readable string
  static String formatMinutesToDuration(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}m';
  }

  /// Format duration from seconds to readable string
  static String formatSecondsToTimer(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Format water amount (ml to L if needed)
  static String formatWaterAmount(int ml) {
    if (ml >= 1000) {
      return '${(ml / 1000).toStringAsFixed(1)}L';
    }
    return '${ml}ml';
  }

  /// Format streak count
  static String formatStreak(int days) {
    if (days == 1) return '1 day';
    return '$days days';
  }

  /// Truncate text with ellipsis
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}
