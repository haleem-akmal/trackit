import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../config/routes/route_names.dart';
import '../../../../config/themes/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../bloc/tracker_config_bloc.dart';

/// Premium Select Trackers screen — bouncy bento grid
class SelectTrackersScreen extends StatelessWidget {
  const SelectTrackersScreen({super.key});

  static const _trackers = [
    _TrackerItem(
      'habit_tracker',
      'Habits',
      Iconsax.activity,
      Color(0xFF6C5CE7),
    ),
    _TrackerItem(
      'expense_tracker',
      'Expenses',
      Iconsax.wallet_3,
      Color(0xFF00B894),
    ),
    _TrackerItem(
      'todo_tracker',
      'To-Do',
      Iconsax.task_square,
      Color(0xFFFF7675),
    ),
    _TrackerItem('study_tracker', 'Study', Iconsax.book_1, Color(0xFFFDCB6E)),
    _TrackerItem(
      'fitness_tracker',
      'Fitness',
      Iconsax.weight,
      Color(0xFFE17055),
    ),
    _TrackerItem('water_tracker', 'Water', Iconsax.drop, Color(0xFF74B9FF)),
    _TrackerItem(
      'mood_tracker',
      'Mood',
      Iconsax.emoji_happy,
      Color(0xFFFF6B81),
    ),
    _TrackerItem('sleep_tracker', 'Sleep', Iconsax.moon, Color(0xFFA29BFE)),
    _TrackerItem('reading_tracker', 'Reading', Iconsax.book, Color(0xFFFF9F43)),
    _TrackerItem('goal_tracker', 'Goals', Iconsax.flag, Color(0xFF55EFC4)),
  ];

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
                ? [
                    const Color(0xFF0F0B1A),
                    const Color(0xFF1A1230),
                    const Color(0xFF0D0A14),
                  ]
                : [
                    const Color(0xFFF8F6FF),
                    const Color(0xFFF0ECFF),
                    const Color(0xFFFFF8F0),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Background glow
            Positioned(
              top: -60,
              right: -40,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: isDark ? 0.15 : 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 16, 28, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                              'Choose Your\nTrackers 🎯',
                              style: GoogleFonts.poppins(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                height: 1.15,
                                letterSpacing: -1,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                            )
                            .animate()
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: 0.15, end: 0),
                        const SizedBox(height: 8),
                        Text(
                          'Select at least 3 to get started',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                  // Grid
                  Expanded(
                    child: BlocBuilder<TrackerConfigBloc, TrackerConfigState>(
                      builder: (context, state) {
                        if (state is TrackerConfigLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final config = state is TrackerConfigLoaded
                            ? state.config
                            : state is TrackerConfigSaving
                            ? state.config
                            : <String, bool>{};

                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 140),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: 1.15,
                              ),
                          itemCount: _trackers.length,
                          itemBuilder: (context, index) {
                            final tracker = _trackers[index];
                            final isSelected = config[tracker.key] ?? false;
                            return _TrackerCard(
                              tracker: tracker,
                              isSelected: isSelected,
                              index: index,
                              onTap: () {
                                context.read<TrackerConfigBloc>().add(
                                  ToggleTracker(tracker.key),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Bottom fixed bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BlocConsumer<TrackerConfigBloc, TrackerConfigState>(
                listener: (context, state) {
                  if (state is TrackerConfigSaved) {
                    context.go(RouteNames.homePath);
                  } else if (state is TrackerConfigError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  int selectedCount = 0;
                  bool isSaving = false;
                  if (state is TrackerConfigLoaded) {
                    selectedCount = state.selectedCount;
                  } else if (state is TrackerConfigSaving) {
                    selectedCount = state.config.values.where((v) => v).length;
                    isSaving = true;
                  }

                  final canContinue = selectedCount >= 3;

                  return Container(
                    padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                const Color(0xFF0F0B1A).withValues(alpha: 0),
                                const Color(0xFF0F0B1A),
                              ]
                            : [
                                const Color(0xFFF8F6FF).withValues(alpha: 0),
                                const Color(0xFFF8F6FF),
                              ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Counter
                        Text(
                              '$selectedCount selected',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: canContinue
                                    ? AppColors.primary
                                    : (isDark
                                          ? AppColors.grey600
                                          : AppColors.grey400),
                              ),
                            )
                            .animate(target: canContinue ? 1 : 0)
                            .scale(
                              begin: const Offset(0.95, 0.95),
                              end: const Offset(1, 1),
                            ),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          text: 'CONTINUE',
                          isLoading: isSaving,
                          onPressed: canContinue
                              ? () => context.read<TrackerConfigBloc>().add(
                                  const SaveTrackers(),
                                )
                              : null,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Tracker Card ──────────────────────────────────────

class _TrackerCard extends StatelessWidget {
  final _TrackerItem tracker;
  final bool isSelected;
  final int index;
  final VoidCallback onTap;

  const _TrackerCard({
    required this.tracker,
    required this.isSelected,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
          onTap: onTap,
          child: AnimatedScale(
            scale: isSelected ? 1.02 : 1.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: isDark
                    ? (isSelected
                          ? tracker.color.withValues(alpha: 0.12)
                          : Colors.white.withValues(alpha: 0.04))
                    : (isSelected
                          ? tracker.color.withValues(alpha: 0.08)
                          : Colors.white.withValues(alpha: 0.8)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? tracker.color.withValues(alpha: 0.6)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.black.withValues(alpha: 0.04)),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: tracker.color.withValues(alpha: 0.25),
                      blurRadius: 20,
                      spreadRadius: -2,
                      offset: const Offset(0, 4),
                    ),
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.2)
                        : Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: tracker.color.withValues(
                              alpha: isDark ? 0.2 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            tracker.icon,
                            size: 22,
                            color: tracker.color,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tracker.label,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Check overlay
                  if (isSelected)
                    Positioned(
                      top: 12,
                      right: 12,
                      child:
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: tracker.color,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: tracker.color.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ).animate().scale(
                            begin: const Offset(0, 0),
                            end: const Offset(1, 1),
                            duration: 300.ms,
                            curve: Curves.elasticOut,
                          ),
                    ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 350.ms, delay: (80 * index).ms)
        .slideY(
          begin: 0.15,
          end: 0,
          duration: 400.ms,
          delay: (80 * index).ms,
          curve: Curves.easeOutCubic,
        );
  }
}

// ─── Model ────────────────────────────────────────────

class _TrackerItem {
  final String key;
  final String label;
  final IconData icon;
  final Color color;

  const _TrackerItem(this.key, this.label, this.icon, this.color);
}
