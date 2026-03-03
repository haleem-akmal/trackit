import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../config/themes/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../domain/entities/habit_entity.dart';
import '../bloc/habit_bloc.dart';
import '../widgets/color_picker.dart';
import '../widgets/icon_picker.dart';

/// Premium add-habit screen with pickers
class AddHabitScreen extends StatefulWidget {
  final HabitEntity? habitToEdit;
  const AddHabitScreen({super.key, this.habitToEdit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  String _selectedIcon = '📌';
  String _selectedColor = '#6C63FF';
  String _selectedCategory = 'health';
  String _selectedTimeOfDay = 'morning';
  String _selectedFrequency = 'daily';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.habitToEdit != null) {
      final h = widget.habitToEdit!;
      _nameController.text = h.name;
      _descController.text = h.description ?? '';
      _selectedIcon = h.icon;
      _selectedColor = h.color;
      _selectedCategory = h.category;
      _selectedTimeOfDay = h.timeOfDay;
      _selectedFrequency = h.frequency;
    }
  }

  static const _categories = [
    'health',
    'fitness',
    'mindfulness',
    'productivity',
    'learning',
    'social',
    'general',
  ];

  static const _categoryIcons = {
    'health': '❤️',
    'fitness': '💪',
    'mindfulness': '🧘',
    'productivity': '📈',
    'learning': '📚',
    'social': '👥',
    'general': '⭐',
  };

  static const _times = ['morning', 'afternoon', 'evening', 'night', 'anytime'];
  static const _timeIcons = {
    'morning': '☀️',
    'afternoon': '🌤️',
    'evening': '🌅',
    'night': '🌙',
    'anytime': '⏰',
  };

  static const _frequencies = ['daily', 'weekdays', 'weekends', 'custom'];

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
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
          child: BlocListener<HabitBloc, HabitState>(
            listener: (context, state) {
              if (state is HabitLoaded) {
                setState(() => _isLoading = false);
                context.pop();
              } else if (state is HabitError) {
                setState(() => _isLoading = false);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            child: Column(
              children: [
                // App bar
                Padding(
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
                        widget.habitToEdit != null ? 'Edit Habit' : 'New Habit',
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
                  ),
                ),
                const SizedBox(height: 20),
                // Form
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              label: 'Habit Name',
                              hint: 'e.g. Drink water',
                              controller: _nameController,
                              prefixIcon: const Icon(Iconsax.edit, size: 18),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Name is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            CustomTextField(
                              label: 'Description (optional)',
                              hint: 'Why this habit matters...',
                              controller: _descController,
                              maxLines: 2,
                              prefixIcon: const Icon(
                                Iconsax.document_text,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Icon picker
                      IconPickerWidget(
                        selectedIcon: _selectedIcon,
                        onIconSelected: (v) =>
                            setState(() => _selectedIcon = v),
                      ).animate().fadeIn(duration: 300.ms, delay: 100.ms),
                      const SizedBox(height: 24),

                      // Color picker
                      ColorPickerWidget(
                        selectedColor: _selectedColor,
                        onColorSelected: (v) =>
                            setState(() => _selectedColor = v),
                      ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
                      const SizedBox(height: 24),

                      // Category chips
                      _buildChipSection(
                        'Category',
                        _categories,
                        _selectedCategory,
                        (v) => setState(() => _selectedCategory = v),
                        _categoryIcons,
                        isDark,
                      ).animate().fadeIn(duration: 300.ms, delay: 300.ms),
                      const SizedBox(height: 24),

                      // Time of day
                      _buildChipSection(
                        'Time of Day',
                        _times,
                        _selectedTimeOfDay,
                        (v) => setState(() => _selectedTimeOfDay = v),
                        _timeIcons,
                        isDark,
                      ).animate().fadeIn(duration: 300.ms, delay: 400.ms),
                      const SizedBox(height: 24),

                      // Frequency
                      _buildChipSection(
                        'Frequency',
                        _frequencies,
                        _selectedFrequency,
                        (v) => setState(() => _selectedFrequency = v),
                        null,
                        isDark,
                      ).animate().fadeIn(duration: 300.ms, delay: 500.ms),
                      const SizedBox(height: 32),

                      // Save button
                      PrimaryButton(
                            text: widget.habitToEdit != null
                                ? 'UPDATE HABIT'
                                : 'CREATE HABIT',
                            isLoading: _isLoading,
                            onPressed: _onSave,
                          )
                          .animate()
                          .fadeIn(duration: 400.ms, delay: 600.ms)
                          .slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChipSection(
    String title,
    List<String> options,
    String selected,
    ValueChanged<String> onSelected,
    Map<String, String>? icons,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final isActive = opt == selected;
            final emoji = icons?[opt];
            return GestureDetector(
              onTap: () => onSelected(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : Colors.black.withValues(alpha: 0.03)),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isActive
                        ? AppColors.primary.withValues(alpha: 0.5)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  emoji != null
                      ? '$emoji ${opt[0].toUpperCase()}${opt.substring(1)}'
                      : opt[0].toUpperCase() + opt.substring(1),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    color: isActive
                        ? AppColors.primary
                        : (isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userId = Supabase.instance.client.auth.currentUser!.id;

    final habit = HabitEntity(
      id: widget.habitToEdit?.id ?? '',
      userId: userId,
      name: _nameController.text.trim(),
      description: _descController.text.trim().isEmpty
          ? null
          : _descController.text.trim(),
      icon: _selectedIcon,
      color: _selectedColor,
      category: _selectedCategory,
      frequency: _selectedFrequency,
      timeOfDay: _selectedTimeOfDay,
      createdAt: widget.habitToEdit?.createdAt ?? DateTime.now(),
    );

    if (widget.habitToEdit != null) {
      context.read<HabitBloc>().add(UpdateHabitEvent(habit));
    } else {
      context.read<HabitBloc>().add(AddHabitEvent(habit));
    }
  }
}
