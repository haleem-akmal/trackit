import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../config/routes/route_names.dart';
import '../../../../config/themes/app_colors.dart';
import '../../domain/entities/dashboard_data.dart';
import '../bloc/dashboard_bloc.dart';
import '../widgets/greeting_header.dart';
import '../widgets/progress_hero_card.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/quote_card.dart';
import '../widgets/tracker_summary_card.dart';

/// Premium Dashboard Screen with bento box aesthetic
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(const LoadDashboard());
  }

  Future<void> _onRefresh() async {
    context.read<DashboardBloc>().add(const RefreshDashboard());
    // Wait for the next loaded state
    await context.read<DashboardBloc>().stream.firstWhere(
      (s) => s is DashboardLoaded || s is DashboardError,
    );
  }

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
          child: BlocBuilder<DashboardBloc, DashboardState>(
            builder: (context, state) {
              if (state is DashboardLoading) {
                return _buildShimmer(isDark);
              }
              if (state is DashboardError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Iconsax.warning_2,
                        size: 48,
                        color: isDark ? AppColors.grey600 : AppColors.grey400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Something went wrong',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => context.read<DashboardBloc>().add(
                          const LoadDashboard(),
                        ),
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                );
              }
              if (state is DashboardLoaded) {
                return _buildContent(context, state.data, isDark);
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, DashboardData data, bool isDark) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Greeting
          GreetingHeader(
            userName: data.userName,
            avatarUrl: data.avatarUrl,
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 24),

          // Hero card
          ProgressHeroCard(streak: data.streak, progress: data.overallProgress)
              .animate()
              .fadeIn(duration: 500.ms, delay: 100.ms)
              .slideY(begin: 0.12, end: 0, curve: Curves.easeOutCubic),
          const SizedBox(height: 20),

          // Quick actions
          QuickActionsRow(
                onAddEntry: () => context.push(RouteNames.expensesPath),
                onAddWater: () => context.push(RouteNames.waterPath),
                onCheckHabit: () => context.push(RouteNames.habitsPath),
              )
              .animate()
              .fadeIn(duration: 400.ms, delay: 200.ms)
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: 24),

          // Section title
          Text(
            'Today\'s Progress',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
          const SizedBox(height: 14),

          // Tracker summary grid (only enabled trackers)
          _buildTrackerGrid(context, data, isDark),
          const SizedBox(height: 20),

          // Quote
          const QuoteCard()
              .animate()
              .fadeIn(duration: 500.ms, delay: 800.ms)
              .slideY(begin: 0.08, end: 0),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildTrackerGrid(
    BuildContext context,
    DashboardData data,
    bool isDark,
  ) {
    final cards = <Widget>[];
    int index = 0;

    if (data.enabledTrackers['habit_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.activity,
              color: AppColors.habitColor,
              name: 'Habits',
              value: '${data.habitsCompleted}/${data.habitsTotal}',
              subtitle: 'completed today',
              progress: data.habitsTotal > 0
                  ? data.habitsCompleted / data.habitsTotal
                  : 0,
              onTap: () => context.push(RouteNames.habitsPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (data.enabledTrackers['expense_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.wallet_3,
              color: AppColors.expenseColor,
              name: 'Expenses',
              value: 'Rs ${data.todayExpenses.toStringAsFixed(0)}',
              subtitle: 'spent today',
              onTap: () => context.push(RouteNames.expensesPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (data.enabledTrackers['todo_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.task_square,
              color: AppColors.todoColor,
              name: 'To-Do',
              value: '${data.tasksCompleted}/${data.tasksTotal}',
              subtitle: 'tasks done',
              progress: data.tasksTotal > 0
                  ? data.tasksCompleted / data.tasksTotal
                  : 0,
              onTap: () => context.push(RouteNames.tasksPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (data.enabledTrackers['study_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.book_1,
              color: AppColors.studyColor,
              name: 'Study',
              value: '${data.studyMinutes}m',
              subtitle: 'focused today',
              onTap: () => context.push(RouteNames.studyPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (data.enabledTrackers['water_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.drop,
              color: AppColors.waterColor,
              name: 'Water',
              value: '${data.waterMl}ml',
              subtitle: 'of 2500ml goal',
              progress: data.waterMl / 2500,
              onTap: () => context.push(RouteNames.waterPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (data.enabledTrackers['mood_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.emoji_happy,
              color: AppColors.moodColor,
              name: 'Mood',
              value: data.moodEmoji ?? '—',
              subtitle: data.moodEmoji != null ? 'logged today' : 'not logged',
              onTap: () => context.push(RouteNames.moodPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (data.enabledTrackers['sleep_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      final hours = data.sleepMinutes ~/ 60;
      final mins = data.sleepMinutes % 60;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.moon,
              color: AppColors.sleepColor,
              name: 'Sleep',
              value: data.sleepMinutes > 0 ? '${hours}h ${mins}m' : '—',
              subtitle: data.sleepMinutes > 0 ? 'last night' : 'not logged',
              onTap: () => context.push(RouteNames.sleepPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (data.enabledTrackers['fitness_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.weight,
              color: AppColors.fitnessColor,
              name: 'Fitness',
              value: '—',
              subtitle: 'track a workout',
              onTap: () => context.push(RouteNames.fitnessPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (data.enabledTrackers['reading_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.book,
              color: AppColors.readingColor,
              name: 'Reading',
              value: '—',
              subtitle: 'log your pages',
              onTap: () => context.push(RouteNames.readingPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (data.enabledTrackers['goal_tracker'] == true) {
      final delay = (350 + index * 80).ms;
      cards.add(
        TrackerSummaryCard(
              icon: Iconsax.flag,
              color: AppColors.goalColor,
              name: 'Goals',
              value: '—',
              subtitle: 'set your goals',
              onTap: () => context.push(RouteNames.goalsPath),
            )
            .animate()
            .fadeIn(duration: 350.ms, delay: delay)
            .slideY(begin: 0.1, end: 0, delay: delay),
      );
      index++;
    }

    if (cards.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            'No trackers enabled. Go to Settings to enable.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.05,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: cards,
    );
  }

  Widget _buildShimmer(bool isDark) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        // Greeting shimmer
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shimmerBlock(120, 14, isDark),
                  const SizedBox(height: 8),
                  _shimmerBlock(160, 24, isDark),
                ],
              ),
            ),
            _shimmerBlock(44, 44, isDark, radius: 14),
          ],
        ),
        const SizedBox(height: 24),
        // Hero shimmer
        _shimmerBlock(double.infinity, 140, isDark, radius: 24),
        const SizedBox(height: 20),
        // Quick actions shimmer
        Row(
          children: [
            Expanded(
              child: _shimmerBlock(double.infinity, 44, isDark, radius: 14),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _shimmerBlock(double.infinity, 44, isDark, radius: 14),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _shimmerBlock(double.infinity, 44, isDark, radius: 14),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _shimmerBlock(140, 18, isDark),
        const SizedBox(height: 14),
        // Grid shimmer
        GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(
            4,
            (_) => _shimmerBlock(
              double.infinity,
              double.infinity,
              isDark,
              radius: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _shimmerBlock(
    double width,
    double height,
    bool isDark, {
    double radius = 8,
  }) {
    return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(radius),
          ),
        )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(
          duration: 1200.ms,
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.white.withValues(alpha: 0.7),
        );
  }
}
