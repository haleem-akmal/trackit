import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../config/routes/route_names.dart';
import '../../../../config/themes/app_colors.dart';

/// Quick-add bottom sheet with blurred backdrop and icon grid
class QuickAddSheet extends StatelessWidget {
  const QuickAddSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          constraints: BoxConstraints(maxHeight: screenHeight * 0.65),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkBackground.withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.92),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.04),
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.grey600 : AppColors.grey300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Quick Add',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'What would you like to track?',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ).animate().fadeIn(duration: 300.ms, delay: 80.ms),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                  children: _quickAddItems(context),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _quickAddItems(BuildContext context) {
    final items = [
      const _QuickAddItem(
        'Habit',
        Iconsax.repeat,
        AppColors.habitColor,
        RouteNames.addHabitPath,
      ),
      const _QuickAddItem(
        'Expense',
        Iconsax.wallet_3,
        AppColors.expenseColor,
        RouteNames.expensesPath,
      ),
      const _QuickAddItem(
        'Task',
        Iconsax.task_square,
        AppColors.todoColor,
        RouteNames.tasksPath,
      ),
      const _QuickAddItem(
        'Mood',
        Iconsax.emoji_happy,
        AppColors.moodColor,
        RouteNames.moodPath,
      ),
      const _QuickAddItem(
        'Water',
        Iconsax.drop,
        AppColors.waterColor,
        RouteNames.waterPath,
      ),
      const _QuickAddItem(
        'Study',
        Iconsax.book,
        AppColors.studyColor,
        RouteNames.studyPath,
      ),
      const _QuickAddItem(
        'Sleep',
        Iconsax.moon,
        AppColors.sleepColor,
        RouteNames.sleepPath,
      ),
      const _QuickAddItem(
        'Workout',
        Iconsax.weight,
        AppColors.fitnessColor,
        RouteNames.fitnessPath,
      ),
    ];

    return items.asMap().entries.map((entry) {
      final i = entry.key;
      final item = entry.value;
      return _buildQuickAddTile(context, item, i);
    }).toList();
  }

  Widget _buildQuickAddTile(
    BuildContext context,
    _QuickAddItem item,
    int index,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
          onTap: () {
            Navigator.pop(context);
            context.push(item.route);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: isDark ? 0.15 : 0.1),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: item.color.withValues(alpha: 0.15)),
                ),
                child: Icon(item.icon, color: item.color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                item.label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(
          duration: 300.ms,
          delay: Duration(milliseconds: 60 + (index * 40)),
        )
        .scale(
          begin: const Offset(0.7, 0.7),
          end: const Offset(1, 1),
          delay: Duration(milliseconds: 60 + (index * 40)),
          duration: 300.ms,
          curve: Curves.easeOutBack,
        );
  }
}

class _QuickAddItem {
  final String label;
  final IconData icon;
  final Color color;
  final String route;

  const _QuickAddItem(this.label, this.icon, this.color, this.route);
}
