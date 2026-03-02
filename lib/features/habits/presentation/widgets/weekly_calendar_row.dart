import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../config/themes/app_colors.dart';

/// Horizontal scrollable week calendar row showing ✅ or ⬜ per day
class WeeklyCalendarRow extends StatelessWidget {
  final DateTime selectedDate;
  final Set<DateTime> completedDates;
  final ValueChanged<DateTime>? onDateTap;

  const WeeklyCalendarRow({
    super.key,
    required this.selectedDate,
    this.completedDates = const {},
    this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Build list of 7 days (Mon - Sun) for current week
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final days = List.generate(7, (i) => weekStart.add(Duration(days: i)));

    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.black.withValues(alpha: 0.03),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: days.map((day) {
          final isToday = day == today;
          final isSelected =
              day.year == selectedDate.year &&
              day.month == selectedDate.month &&
              day.day == selectedDate.day;
          final isCompleted = completedDates.any(
            (d) =>
                d.year == day.year && d.month == day.month && d.day == day.day,
          );

          return GestureDetector(
            onTap: () => onDateTap?.call(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isToday && !isSelected
                    ? Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        width: 1,
                      )
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E').format(day).substring(0, 2),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isCompleted ? '✅' : '${day.day}',
                    style: isCompleted
                        ? const TextStyle(fontSize: 14)
                        : GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: isToday
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isSelected
                                ? AppColors.primary
                                : (isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary),
                          ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
