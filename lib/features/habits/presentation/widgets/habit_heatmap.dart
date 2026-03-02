import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../config/themes/app_colors.dart';
import '../../domain/entities/habit_log_entity.dart';

/// GitHub-style contribution heatmap using table_calendar
class HabitHeatmap extends StatelessWidget {
  final List<HabitLogEntity> logs;
  final Color habitColor;

  const HabitHeatmap({super.key, required this.logs, required this.habitColor});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();

    // Build a set of completed dates
    final completedDates = <DateTime>{};
    final missedDates = <DateTime>{};

    for (final log in logs) {
      final d = DateTime(log.logDate.year, log.logDate.month, log.logDate.day);
      if (log.isCompleted) {
        completedDates.add(d);
      } else {
        missedDates.add(d);
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.04),
        ),
      ),
      child: TableCalendar(
        firstDay: DateTime(now.year, now.month - 2, 1),
        lastDay: now,
        focusedDay: now,
        calendarFormat: CalendarFormat.month,
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          leftChevronIcon: Icon(
            Icons.chevron_left_rounded,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
          rightChevronIcon: Icon(
            Icons.chevron_right_rounded,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
          weekendStyle: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
        calendarStyle: const CalendarStyle(
          outsideDaysVisible: false,
          cellMargin: EdgeInsets.all(3),
        ),
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, focusedDay) {
            return _buildDayCell(
              day,
              completedDates,
              missedDates,
              isDark,
              false,
            );
          },
          todayBuilder: (context, day, focusedDay) {
            return _buildDayCell(
              day,
              completedDates,
              missedDates,
              isDark,
              true,
            );
          },
          disabledBuilder: (context, day, focusedDay) {
            return _buildDayCell(
              day,
              completedDates,
              missedDates,
              isDark,
              false,
              disabled: true,
            );
          },
        ),
      ),
    );
  }

  Widget _buildDayCell(
    DateTime day,
    Set<DateTime> completed,
    Set<DateTime> missed,
    bool isDark,
    bool isToday, {
    bool disabled = false,
  }) {
    final d = DateTime(day.year, day.month, day.day);
    final isCompleted = completed.contains(d);
    final isMissed = missed.contains(d) && !isCompleted;

    Color bgColor;
    Color textColor;

    if (isCompleted) {
      bgColor = habitColor.withValues(alpha: 0.7);
      textColor = Colors.white;
    } else if (isMissed) {
      bgColor = AppColors.error.withValues(alpha: isDark ? 0.2 : 0.12);
      textColor = isDark
          ? AppColors.darkTextSecondary
          : AppColors.lightTextSecondary;
    } else if (disabled) {
      bgColor = Colors.transparent;
      textColor = isDark ? AppColors.grey700 : AppColors.grey300;
    } else {
      bgColor = isDark
          ? Colors.white.withValues(alpha: 0.03)
          : Colors.black.withValues(alpha: 0.02);
      textColor = isDark
          ? AppColors.darkTextPrimary
          : AppColors.lightTextPrimary;
    }

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: isToday ? Border.all(color: habitColor, width: 1.5) : null,
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isCompleted || isToday
                ? FontWeight.w700
                : FontWeight.w500,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
