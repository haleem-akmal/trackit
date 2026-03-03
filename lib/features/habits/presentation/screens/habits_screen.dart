import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../config/routes/route_names.dart';
import '../../../../config/themes/app_colors.dart';
import '../../domain/entities/habit_entity.dart';
import '../bloc/habit_bloc.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_task_bottom_sheet.dart';
import '../widgets/weekly_calendar_row.dart';

/// Premium habit list grouped by time_of_day
class HabitListScreen extends StatefulWidget {
  const HabitListScreen({super.key});

  @override
  State<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends State<HabitListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HabitBloc>().add(const LoadHabits());
  }

  Color _hexToColor(String hex) {
    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
  }

  static const _timeGroups = [
    'morning',
    'afternoon',
    'evening',
    'night',
    'anytime',
  ];
  static const _timeLabels = {
    'morning': 'Morning ☀️',
    'afternoon': 'Afternoon 🌤️',
    'evening': 'Evening 🌅',
    'night': 'Night 🌙',
    'anytime': 'Anytime ⏰',
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0F0B1A), const Color(0xFF131020)]
                : [const Color(0xFFF8F6FF), const Color(0xFFF5F3FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<HabitBloc, HabitState>(
            buildWhen: (previous, current) {
              return current is HabitLoading ||
                  current is HabitError ||
                  current is HabitLoaded ||
                  current is HabitInitial;
            },
            builder: (context, state) {
              if (state is HabitLoading || state is HabitInitial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is HabitError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.message,
                        style: GoogleFonts.poppins(color: AppColors.error),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.read<HabitBloc>().add(const LoadHabits()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              if (state is HabitLoaded) {
                return _buildContent(context, state, isDark);
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
      floatingActionButton:
          FloatingActionButton(
            onPressed: () => context.push(RouteNames.addHabitPath),
            backgroundColor: AppColors.primary,
            child: const Icon(Iconsax.add, color: Colors.white),
          ).animate().scale(
            begin: const Offset(0.8, 0.8),
            end: const Offset(1, 1),
            duration: 400.ms,
            delay: 500.ms,
            curve: Curves.elasticOut,
          ),
    );
  }

  Widget _buildContent(BuildContext context, HabitLoaded state, bool isDark) {
    final habits = state.habits;
    final todayCompleted = state.todayLogs
        .where((l) => l.isCompleted)
        .map((l) => l.habitId)
        .toSet();
    return RefreshIndicator(
      onRefresh: () async {
        context.read<HabitBloc>().add(const LoadHabits());
        await context.read<HabitBloc>().stream.firstWhere(
          (s) => s is HabitLoaded || s is HabitError,
        );
      },
      color: AppColors.primary,
      child: CustomScrollView(
        slivers: [
          // App bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.black.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Iconsax.arrow_left,
                        size: 20,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Habits',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Weekly calendar
          SliverToBoxAdapter(
            child:
                Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: WeeklyCalendarRow(
                        selectedDate: state.selectedDate,
                        completedDates: todayCompleted.isNotEmpty
                            ? {state.selectedDate}
                            : {},
                        onDateTap: (date) {
                          if (date != state.selectedDate) {
                            context.read<HabitBloc>().add(
                              LoadHabitsForDate(date),
                            );
                          }
                        },
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 100.ms)
                    .slideY(begin: 0.1, end: 0),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Stats banner
          SliverToBoxAdapter(
            child:
                Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _StatsBanner(
                        completed: state.completedCount,
                        total: habits.length,
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 200.ms)
                    .slideY(begin: 0.1, end: 0),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // Grouped habits
          if (habits.isEmpty)
            SliverToBoxAdapter(child: _buildEmptyState(isDark))
          else
            ..._buildGroupedHabits(context, habits, state, isDark),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedHabits(
    BuildContext context,
    List<HabitEntity> habits,
    HabitLoaded state,
    bool isDark,
  ) {
    final widgets = <Widget>[];
    int cardIndex = 0;

    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final selectedStart = DateTime(
      state.selectedDate.year,
      state.selectedDate.month,
      state.selectedDate.day,
    );
    final isViewOnly = selectedStart.isBefore(todayStart);

    for (final group in _timeGroups) {
      final groupHabits = habits.where((h) => h.timeOfDay == group).toList();
      if (groupHabits.isEmpty) continue;

      // Sticky group header
      widgets.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child:
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : AppColors.primary.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.04)
                          : AppColors.primary.withValues(alpha: 0.06),
                    ),
                  ),
                  child: Text(
                    _timeLabels[group] ?? group,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ).animate().fadeIn(
                  duration: 300.ms,
                  delay: (300 + cardIndex * 50).ms,
                ),
          ),
        ),
      );

      // Habit cards
      widgets.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final habit = groupHabits[index];
              final isCompleted = state.isCompletedToday(habit.id);
              final thisIndex = cardIndex++;

              return HabitCard(
                    name: habit.name,
                    icon: habit.icon,
                    color: _hexToColor(habit.color),
                    category: habit.category,
                    timeOfDay: habit.timeOfDay,
                    isCompleted: isCompleted,
                    isViewOnly: isViewOnly,
                    onToggle: () {
                      context.read<HabitBloc>().add(
                        ToggleHabitEvent(
                          habitId: habit.id,
                          date: state.selectedDate,
                          isCompleted: !isCompleted,
                        ),
                      );
                    },
                    onTap: () async {
                      final logs = state.todayLogs.where(
                        (l) => l.habitId == habit.id,
                      );
                      final String note = logs.isNotEmpty
                          ? (logs.first.notes ?? '')
                          : '';

                      final shouldNavigate = await showModalBottomSheet<bool>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) => MultiBlocProvider(
                          providers: [
                            BlocProvider.value(
                              value: context.read<HabitBloc>(),
                            ),
                          ],
                          child: HabitTaskBottomSheet(
                            habitId: habit.id,
                            habitName: habit.name,
                            date: state.selectedDate,
                            initialNote: note,
                            isCompleted: isCompleted,
                          ),
                        ),
                      );

                      if (shouldNavigate == true && context.mounted) {
                        context.push('${RouteNames.habitsPath}/${habit.id}');
                      }
                    },
                  )
                  .animate()
                  .fadeIn(duration: 350.ms, delay: (350 + thisIndex * 60).ms)
                  .slideX(
                    begin: 0.05,
                    end: 0,
                    delay: (350 + thisIndex * 60).ms,
                  );
            }, childCount: groupHabits.length),
          ),
        ),
      );
    }

    return widgets;
  }

  Widget _buildEmptyState(bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 60),
        Text('🎯', style: GoogleFonts.poppins(fontSize: 56)),
        const SizedBox(height: 16),
        Text(
          'No habits yet',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Start building your daily routine',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }
}

class _StatsBanner extends StatelessWidget {
  final int completed;
  final int total;

  const _StatsBanner({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF4A42E0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _StatItem(label: '🎯 Done', value: '$completed'),
          Container(
            width: 1,
            height: 32,
            color: Colors.white.withValues(alpha: 0.2),
          ),
          _StatItem(label: '✅ Today', value: '$completed/$total'),
          Container(
            width: 1,
            height: 32,
            color: Colors.white.withValues(alpha: 0.2),
          ),
          _StatItem(
            label: '📊 Rate',
            value: total > 0 ? '${(completed / total * 100).round()}%' : '0%',
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
